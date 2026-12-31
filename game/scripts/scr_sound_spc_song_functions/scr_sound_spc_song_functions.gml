/// @function sound_spc_load_songs(_entries, _files)
/// @desc Prepares the songs of the table, and loads the files that are not loaded yet.
/// @param {Struct} _entries Songs as they are in the table, by name
/// @param {Struct} _files Buffers of the loaded files by name. New ones are added
function sound_spc_load_songs(_entries, _files) {
  var _names = variable_struct_get_names(_entries);
  for (var i = 0; i < array_length(_names); i++) {
    var _entry = _entries[$ _names[i]];
    var _data = sound_spc_load_file(_entry.File, _files);
    if (_data == -1)
      continue;

    var _background = undefined;
    if (variable_struct_exists(_entry, "Background")) {
      _background = {
        data: sound_spc_load_file(_entry.Background.File, _files),
        gain: _entry.Background.Gain,
        channel: _entry.Background.Channel,
        repeat_after: _entry.Background.RepeatAfter
      };
    }

    global.spc_songs[$ _names[i]] = {
      data: _data,
      gain: _entry.Gain,
      start: _entry[$ "Start"] ?? 0,
      length: _entry[$ "Length"] ?? 0,
      fade_out: _entry[$ "FadeOut"] ?? 0,
      effect_echo: _entry[$ "EffectEcho"] ?? true,
      echo: _entry[$ "Echo"] ?? {},
      background: _background
    };
  }
}

/// @function sound_spc_song_start_updates()
/// @desc Keeps the current song up to date from now on, in every room.
function sound_spc_song_start_updates() {
  // The old one is gone if the game was restarted
  if (!is_undefined(global.spc_song_time_source) && time_source_exists(global.spc_song_time_source))
    exit;

  global.spc_song_time_source = time_source_create(
    time_source_global, 1, time_source_units_frames, sound_spc_song_update, [], -1
  );
  time_source_start(global.spc_song_time_source);
}

/// @function sound_spc_song_play(_sound, _loop, _gain, _priority, _options)
/// @desc Plays a song from an SPC file, which replaces the current one. Only the sound system should call this;
/// use sound_play() or music_play() instead.
/// @param {String} _sound Name of the song in the table
/// @param {Bool} _loop True to play it until it is stopped. SPC files loop by themselves
/// @param {Real} _gain Volume from 0 to 1
/// @param {Real} _priority Not used: there is only one song at a time
/// @param {Struct} _options Not used: songs are in stereo and have their own echo
/// @return {Struct} The playing song, or noone
function sound_spc_song_play(_sound, _loop, _gain, _priority, _options) {
  sound_spc_song_stop_all();

  var _entry = global.spc_songs[$ _sound];
  var _playing = {
    entry: _entry,
    length: _loop ? 0 : _entry.length,
    background_id: 0,
    applied_gain: -1,
    gain_from: _gain,
    gain_to: _gain,
    gain_start: current_time,
    gain_time: 0
  };

  sound_spc_song_set_echo(_entry.echo);
  var _volume = sound_spc_song_volume(_playing);
  if (!spc_play(_entry.data, _entry.start * SPC_TICKS_PER_SECOND, _entry.gain * _volume))
    return noone;

  if (!is_undefined(_entry.background)) {
    var _background = _entry.background;
    _playing.background_id = spc_sfx_play(
      _background.data, _background.channel, _background.gain * _volume, 1, 0, 1, 0, 0, _background.repeat_after
    );
  }

  global.spc_song = _playing;
  return _playing;
}

/// @function sound_spc_song_set_echo(_echo)
/// @desc Changes the echo of the song, which sound effects use too. The SPC player keeps these settings for later
/// songs, so this is called for every song, before it starts.
/// @param {Struct} _echo Echo of the song in the table. What is left out stays as the song has it
function sound_spc_song_set_echo(_echo) {
  spc_set_echo(_echo[$ "Level"] ?? 100);
  spc_set_echo_volume_left(_echo[$ "VolumeLeft"]);
  spc_set_echo_volume_right(_echo[$ "VolumeRight"]);
  spc_set_echo_feedback(_echo[$ "Feedback"]);
  spc_set_echo_delay(_echo[$ "Delay"]);
  spc_set_echo_fir(_echo[$ "Filter"]);

  var _on = _echo[$ "ChannelsOn"] ?? [];
  var _off = _echo[$ "ChannelsOff"] ?? [];
  for (var i = 0; i < SPC_CHANNELS; i++) {
    var _enabled = undefined;
    if (array_contains(_on, i))
      _enabled = true;
    else if (array_contains(_off, i))
      _enabled = false;
    spc_set_channel_echo(i, _enabled);
  }
}

/// @function sound_spc_song_volume(_playing)
/// @desc Returns the current volume of a song, with the volume setting and the fade at its end applied.
/// @param {Struct} _playing The playing song
/// @return {Real} Volume, before the gain of the song in the table
function sound_spc_song_volume(_playing) {
  var _volume = sound_spc_get_gain(_playing) * global.sound_gain * global.music_vol;

  if (_playing.length > 0 && _playing.entry.fade_out > 0 && global.spc_song == _playing)
    _volume *= clamp((_playing.length - sound_spc_song_position(_playing)) / _playing.entry.fade_out, 0, 1);

  return _volume;
}

/// @function sound_spc_song_position(_playing)
/// @desc Returns how long the current song has been heard.
/// @param {Struct} _playing The playing song
/// @return {Real} Time in seconds, not counting pauses
function sound_spc_song_position(_playing) {
  return max(spc_get_position(true) - _playing.entry.start, 0);
}

/// @function sound_spc_song_update()
/// @desc Fades the current song and ends it when it is over. Runs every frame.
function sound_spc_song_update() {
  if (global.spc_song == noone)
    exit;

  var _playing = global.spc_song;
  if (_playing.length > 0 && sound_spc_song_position(_playing) >= _playing.length) {
    sound_spc_song_stop_all();
    exit;
  }

  var _volume = sound_spc_song_volume(_playing);
  if (_volume == _playing.applied_gain)
    exit;

  _playing.applied_gain = _volume;
  spc_set_song_gain(_playing.entry.gain * _volume);
  if (_playing.background_id != 0)
    spc_sfx_set_gain(_playing.background_id, _playing.entry.background.gain * _volume);
}

/// @function sound_spc_song_stop(_playing)
/// @desc Stops a song that is played from an SPC file.
/// @param {Struct} _playing What sound_spc_song_play() returned
function sound_spc_song_stop(_playing) {
  if (sound_spc_song_is_playing(_playing))
    sound_spc_song_stop_all();
}

/// @function sound_spc_song_stop_all()
/// @desc Stops the current song.
function sound_spc_song_stop_all() {
  if (global.spc_song == noone)
    exit;

  if (global.spc_song.background_id != 0)
    spc_sfx_stop(global.spc_song.background_id);
  spc_stop();
  global.spc_song = noone;
}

/// @function sound_spc_song_is_playing(_playing)
/// @desc Checks whether a song is still the current one.
/// @param {Struct} _playing What sound_spc_song_play() returned
/// @return {Bool} True also while it is paused
function sound_spc_song_is_playing(_playing) {
  return global.spc_song == _playing;
}

/// @function sound_spc_song_pause(_playing)
/// @desc Pauses a song. Sound effects from SPC files pause with it, as they share its sound chip.
/// @param {Struct} _playing What sound_spc_song_play() returned
function sound_spc_song_pause(_playing) {
  if (sound_spc_song_is_playing(_playing))
    spc_pause();
}

/// @function sound_spc_song_resume(_playing)
/// @desc Continues a paused song.
/// @param {Struct} _playing What sound_spc_song_play() returned
function sound_spc_song_resume(_playing) {
  if (sound_spc_song_is_playing(_playing))
    spc_resume();
}

/// @function sound_spc_song_set_pan(_playing, _pan)
/// @desc Does nothing: songs are in stereo.
/// @param {Struct} _playing What sound_spc_song_play() returned
/// @param {Real} _pan From -1 (left) to 1 (right)
function sound_spc_song_set_pan(_playing, _pan) {
}

/// @function sound_spc_song_set_gain(_playing, _gain, _time)
/// @desc Changes the volume of a song. sound_spc_song_update() applies it.
/// @param {Struct} _playing What sound_spc_song_play() returned
/// @param {Real} _gain Volume from 0 to 1
/// @param {Real} _time Time to reach it, in milliseconds
function sound_spc_song_set_gain(_playing, _gain, _time) {
  _playing.gain_from = sound_spc_get_gain(_playing);
  _playing.gain_to = _gain;
  _playing.gain_start = current_time;
  _playing.gain_time = _time;
}

/// @function sound_spc_song_get_length(_sound)
/// @desc Returns how long a song is when it is not looped.
/// @param {String} _sound Name of the song
/// @return {Real} Length in seconds, or -1 if it only ends when it is stopped
function sound_spc_song_get_length(_sound) {
  var _length = global.spc_songs[$ _sound].length;
  return _length > 0 ? _length : -1;
}

/// @function sound_spc_song_set_volumes(_music, _sfx)
/// @desc Does nothing: sound_spc_song_update() notices when the volume setting changes.
/// @param {Real} _music Volume of the music from 0 to 1
/// @param {Real} _sfx Volume of the sound effects from 0 to 1
function sound_spc_song_set_volumes(_music, _sfx) {
}
