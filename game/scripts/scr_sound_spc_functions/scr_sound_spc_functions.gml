/// @function sound_spc_load()
/// @desc Loads the table of the sounds and songs that are played from SPC files, and those files. Those whose
/// files are missing are left out. If they have a sound asset, it is played instead.
function sound_spc_load() {
  sound_spc_song_start_updates();

  if (variable_struct_names_count(global.spc_sounds) > 0)
    exit; // They stay loaded when the game restarts

  // Sounds start later the more is prepared in advance, but a freeze of the game interrupts them sooner
  spc_set_buffers(SOUND_SPC_BUFFERS);

  var _buffer = buffer_load(GAME_FILE_SOUNDS);
  var _table = json_parse(buffer_read(_buffer, buffer_string));
  buffer_delete(_buffer);

  global.sound_gain = _table.Gain;
  global.sound_master_gain = power(10, _table.MasterGain / 20);
  spc_set_gain(_table.MasterGain); // Sound assets do not go through the SPC player, see sound_asset_set_volumes()

  var _files = {}; // Several sounds can use the same file
  var _names = variable_struct_get_names(_table.Sounds);
  for (var i = 0; i < array_length(_names); i++) {
    var _entry = _table.Sounds[$ _names[i]];
    var _parts = sound_spc_load_parts(_entry.Parts, _files);
    if (array_length(_parts) == array_length(_entry.Parts)) {
      global.spc_sounds[$ _names[i]] = {
        length: _entry.Length,
        repeat_after: _entry[$ "Repeat"] ?? _entry.Length,
        endless: _entry[$ "Endless"] ?? false,
        parts: _parts
      };
    }
  }

  sound_spc_load_songs(_table.Songs, _files);
}

/// @function sound_spc_load_file(_file, _files)
/// @desc Loads an SPC file, unless it is loaded already.
/// @param {String} _file Name of the file, as it is in the table
/// @param {Struct} _files Buffers of the loaded files by name. A new one is added
/// @return {Id.Buffer} The file, or -1 if it is missing
function sound_spc_load_file(_file, _files) {
  if (!variable_struct_exists(_files, _file)) {
    if (!file_exists(GAME_DIR_SPC + _file)) {
      show_debug_message("Missing SPC file: " + _file);
      return -1;
    }
    _files[$ _file] = buffer_load(GAME_DIR_SPC + _file);
  }
  return _files[$ _file];
}

/// @function sound_spc_load_parts(_entries, _files)
/// @desc Prepares the parts of one sound, and loads the files that are not loaded yet.
/// @param {Array<Struct>} _entries Parts as they are in the table
/// @param {Struct} _files Buffers of the loaded files by name. New ones are added
/// @return {Array<Struct>} The parts whose files exist, with every setting filled in
function sound_spc_load_parts(_entries, _files) {
  var _parts = [];
  for (var i = 0; i < array_length(_entries); i++) {
    var _entry = _entries[i];
    var _data = sound_spc_load_file(_entry.File, _files);
    if (_data == -1)
      continue;

    array_push(_parts, {
      data: _data,
      gain: _entry.Gain,
      pitch: _entry[$ "Pitch"] ?? 1,
      speed: _entry[$ "Speed"] ?? 1,
      delay: _entry[$ "Delay"] ?? 0,
      length: _entry[$ "Length"] ?? 0,
      centered: _entry[$ "Centered"] ?? false,
      echo: _entry[$ "Echo"] ?? true
    });
  }
  return _parts;
}

/// @function sound_spc_play(_sound, _loop, _gain, _priority, _options)
/// @desc Plays a sound from SPC files. Only the sound system should call this; use sound_play() instead.
/// @param {String} _sound Name of the sound in the table
/// @param {Bool} _loop True to loop it
/// @param {Real} _gain Volume from 0 to 1
/// @param {Real} _priority Not used: if too many play at once, the oldest one ends
/// @param {Struct} _options The pan and echo that sound_play() was given, and screen_pan, from sound_get_pan()
/// @return {Struct} The playing sound, or noone
function sound_spc_play(_sound, _loop, _gain, _priority, _options) {
  var _entry = global.spc_sounds[$ _sound];
  var _repeat_after = (_loop && !_entry.endless) ? _entry.repeat_after : 0;

  // Sound effects have channels of their own, so the song keeps all of its notes. With the setting they take the
  // song's channels, as on a Super Nintendo. Sounds that already play stay where they are when it changes
  var _channel = global.sfx_cuts_bgm ? SPC_SFX_FREE_CHANNEL : SPC_SFX_EXTRA_CHANNEL;

  var _playing = {
    effects: [],
    endless: _entry.endless,
    pan: _options.pan ?? _options.screen_pan,
    pan_fixed: !is_undefined(_options.pan),
    gain_from: _gain,
    gain_to: _gain,
    gain_start: current_time,
    gain_time: 0
  };

  for (var i = 0; i < array_length(_entry.parts); i++) {
    var _part = _entry.parts[i];
    var _length = 0;
    if (!_loop)
      _length = _part.length > 0 ? _part.length : _entry.length;
    var _pan = _options.pan ?? (_part.centered ? 0 : _options.screen_pan);
    var _echo = _options.echo ?? sound_spc_part_echo(_part);

    var _id = spc_sfx_play(
      _part.data, _channel, sound_spc_part_gain(_part.gain, _gain), _part.pitch, _pan, _part.speed, _part.delay,
      _length, _repeat_after, _echo
    );
    if (_id != 0)
      array_push(_playing.effects, { id: _id, gain: _part.gain, centered: _part.centered });
  }

  return array_length(_playing.effects) > 0 ? _playing : noone;
}

/// @function sound_spc_part_echo(_part)
/// @desc Returns whether a part of a sound uses the echo of the song. As in A Link to the Past, some never do,
/// and some songs do not lend it to any.
/// @param {Struct} _part Part from sound_spc_load_parts()
/// @return {Real} One of the SPC_SFX_ECHO macros
function sound_spc_part_echo(_part) {
  var _song_allows = global.spc_song == noone || global.spc_song.entry.effect_echo;
  return _part.echo && _song_allows ? SPC_SFX_ECHO_AS_SONG : SPC_SFX_ECHO_OFF;
}

/// @function sound_spc_part_gain(_part_gain, _gain)
/// @desc Returns how loud a part of a sound has to be played, with the volume setting applied.
/// @param {Real} _part_gain Gain of the part in the table
/// @param {Real} _gain Volume of the sound from 0 to 1
/// @return {Real} The gain for the SPC player
function sound_spc_part_gain(_part_gain, _gain) {
  return _part_gain * _gain * global.sound_gain * global.sfx_vol;
}

/// @function sound_spc_stop(_playing)
/// @desc Stops a sound that is played from SPC files.
/// @param {Struct} _playing What sound_spc_play() returned
function sound_spc_stop(_playing) {
  for (var i = 0; i < array_length(_playing.effects); i++)
    spc_sfx_stop(_playing.effects[i].id);
}

/// @function sound_spc_stop_all()
/// @desc Stops all sounds that are played from SPC files.
function sound_spc_stop_all() {
  spc_sfx_stop();
}

/// @function sound_spc_is_playing(_playing)
/// @desc Checks whether any part of a sound is still playing or waiting to start.
/// @param {Struct} _playing What sound_spc_play() returned
/// @return {Bool} True also while it is paused
function sound_spc_is_playing(_playing) {
  for (var i = 0; i < array_length(_playing.effects); i++) {
    if (spc_sfx_is_playing(_playing.effects[i].id))
      return true;
  }
  return false;
}

/// @function sound_spc_pause(_playing)
/// @desc Pauses a sound that is played from SPC files.
/// @param {Struct} _playing What sound_spc_play() returned
function sound_spc_pause(_playing) {
  for (var i = 0; i < array_length(_playing.effects); i++)
    spc_sfx_pause(_playing.effects[i].id);
}

/// @function sound_spc_resume(_playing)
/// @desc Continues a paused sound that is played from SPC files.
/// @param {Struct} _playing What sound_spc_play() returned
function sound_spc_resume(_playing) {
  for (var i = 0; i < array_length(_playing.effects); i++)
    spc_sfx_resume(_playing.effects[i].id);
}

/// @function sound_spc_finish(_playing)
/// @desc Lets a looped sound play to its end instead of starting over. Those that loop by themselves have no
/// end, so they stop.
/// @param {Struct} _playing What sound_spc_play() returned
function sound_spc_finish(_playing) {
  if (_playing.endless) {
    sound_spc_stop(_playing);
    exit;
  }

  for (var i = 0; i < array_length(_playing.effects); i++)
    spc_sfx_set_repeat(_playing.effects[i].id, 0);
}

/// @function sound_spc_set_pan(_playing, _pan)
/// @desc Moves a sound to the left or right, unless sound_play() was told where it has to be.
/// @param {Struct} _playing What sound_spc_play() returned
/// @param {Real} _pan From -1 (left) to 1 (right)
function sound_spc_set_pan(_playing, _pan) {
  if (_playing.pan_fixed || _playing.pan == _pan)
    exit;

  _playing.pan = _pan;
  for (var i = 0; i < array_length(_playing.effects); i++) {
    if (!_playing.effects[i].centered)
      spc_sfx_set_pan(_playing.effects[i].id, _pan);
  }
}

/// @function sound_spc_set_gain(_playing, _gain, _time)
/// @desc Changes the volume of a sound that is played from SPC files.
/// @param {Struct} _playing What sound_spc_play() returned
/// @param {Real} _gain Volume from 0 to 1
/// @param {Real} _time Time to reach it, in milliseconds
function sound_spc_set_gain(_playing, _gain, _time) {
  _playing.gain_from = sound_spc_get_gain(_playing);
  _playing.gain_to = _gain;
  _playing.gain_start = current_time;
  _playing.gain_time = _time;

  for (var i = 0; i < array_length(_playing.effects); i++) {
    var _effect = _playing.effects[i];
    spc_sfx_set_gain(_effect.id, sound_spc_part_gain(_effect.gain, _gain), _time / 1000);
  }
}

/// @function sound_spc_get_gain(_playing)
/// @desc Returns the current volume of a sound that is played from SPC files, also while it is changing.
/// @param {Struct} _playing What sound_spc_play() returned
/// @return {Real} Volume from 0 to 1
function sound_spc_get_gain(_playing) {
  var _elapsed = current_time - _playing.gain_start;
  if (_elapsed >= _playing.gain_time)
    return _playing.gain_to;
  return lerp(_playing.gain_from, _playing.gain_to, _elapsed / _playing.gain_time);
}

/// @function sound_spc_get_length(_sound)
/// @desc Returns how long a sound in the table is.
/// @param {String} _sound Name of the sound
/// @return {Real} Length in seconds
function sound_spc_get_length(_sound) {
  return global.spc_sounds[$ _sound].length;
}

/// @function sound_spc_set_volumes(_music, _sfx)
/// @desc Applies the volume settings to the sounds that are playing. Later ones read them when they start.
/// @param {Real} _music Not used: songs have a player of their own
/// @param {Real} _sfx Not used: sound_spc_part_gain() reads the same setting
function sound_spc_set_volumes(_music, _sfx) {
  for (var i = 0; i < array_length(global.sounds_started); i++) {
    var _started = global.sounds_started[i];
    if (_started.player == global.sound_players[SOUND_PLAYER.SPC]) {
      var _time_left = max(_started.id.gain_start + _started.id.gain_time - current_time, 0);
      sound_spc_set_gain(_started.id, _started.id.gain_to, _time_left);
    }
  }
}
