/// @function sound_play(_sound, [_loop], [_gain], [_priority], [_pan], [_echo])
/// @desc Plays a sound or a song. All sound of the game starts here, whatever format it has. No sound overlaps
/// itself: if it is already playing, the old one stops first, so what sound_play() returned for it is over.
/// @param {String} _sound Name of the sound, such as SND_TEXT. Nothing plays if it is noone
/// @param {Bool} [_loop] True to loop it
/// @param {Real} [_gain] Volume from 0 to 1
/// @param {Real} [_priority] Priority of the sound. The least important assets end if too many play at once
/// @param {Real} [_pan] From -1 (left) to 1 (right). By default it depends on the sound and on where the calling
/// instance is. Only for sound effects from SPC files
/// @param {Real} [_echo] One of the SPC_SFX_ECHO macros. By default it depends on the sound and on the song that is
/// playing. Only for sound effects from SPC files
/// @return {Struct} The playing sound for the other sound functions, or noone
function sound_play(_sound, _loop = false, _gain = 1, _priority = 1, _pan = undefined, _echo = undefined) {
  if (!is_string(_sound))
    return noone;

  sound_stop(_sound);
  sound_forget_finished();

  var _player = sound_get_player(_sound);
  var _id = _player.play(_sound, _loop, _gain, _priority, { pan: _pan, screen_pan: sound_get_pan(), echo: _echo });
  if (_id == noone)
    return noone;

  var _started = { sound: _sound, loop: _loop, player: _player, id: _id };
  array_push(global.sounds_started, _started);
  return _started;
}

/// @function sound_get_player(_sound)
/// @desc Returns the player for a sound, which depends on the format it has.
/// @param {String} _sound Name of the sound
/// @return {Struct} One of global.sound_players
function sound_get_player(_sound) {
  var _player = SOUND_PLAYER.ASSET;
  if (variable_struct_exists(global.spc_sounds, _sound))
    _player = SOUND_PLAYER.SPC;
  else if (variable_struct_exists(global.spc_songs, _sound))
    _player = SOUND_PLAYER.SPC_SONG;
  return global.sound_players[_player];
}

/// @function sound_get_pan()
/// @desc Returns how far a sound of the calling instance is to the left or right. Like in A Link to the Past,
/// that depends on which part of the screen the instance is in, wherever the camera has scrolled to. Everything
/// that has no place in the room is in the center: menus, sounds while the game is paused or without Link, and
/// objects at 0, 0, which only control something.
/// @self Id.Instance
/// @return {Real} From -1 (left) to 1 (right)
function sound_get_pan() {
  // global.paused does not exist before the first game starts, so check for Link first
  if (!instance_exists(obj_link) || !instance_exists(obj_camera) || global.paused)
    return 0;
  if (x == 0 && y == 0)
    return 0;

  var _center_x = sprite_exists(sprite_index) ? obj_center_x() : x;
  var _screen_x = _center_x - SOUND_SPRITE_W_2 - obj_camera.X;
  if (_screen_x < SOUND_CENTER_X1)
    return -SOUND_PAN;
  return _screen_x >= SOUND_CENTER_X2 ? SOUND_PAN : 0;
}

/// @function sound_restart(_sound)
/// @desc Plays a sound from its beginning. sound_play() does the same, as no sound overlaps itself.
/// @param {String} _sound Name of the sound
function sound_restart(_sound) {
  sound_play(_sound);
}

/// @function sound_find(_sound)
/// @desc Returns the playing sounds that a parameter of the other sound functions stands for.
/// @param {String|Struct} _sound Name of a sound, for all that play it, or what sound_play() returned
/// @return {Array<Struct>} The sounds. Empty for noone
function sound_find(_sound) {
  if (is_struct(_sound))
    return [_sound];

  var _found = [];
  if (is_string(_sound)) {
    for (var i = 0; i < array_length(global.sounds_started); i++) {
      if (global.sounds_started[i].sound == _sound)
        array_push(_found, global.sounds_started[i]);
    }
  }
  return _found;
}

/// @function sound_forget_finished()
/// @desc Removes the sounds that are over from the list of started sounds.
function sound_forget_finished() {
  // From the end, so that deleting does not skip any
  for (var i = array_length(global.sounds_started) - 1; i >= 0; i--) {
    if (!sound_is_playing(global.sounds_started[i]))
      array_delete(global.sounds_started, i, 1);
  }
}

/// @function sound_is_playing(_sound)
/// @desc Checks whether a sound is playing. Paused sounds count too.
/// @param {String|Struct} _sound Name of a sound, or what sound_play() returned
/// @return {Bool} False for noone
function sound_is_playing(_sound) {
  var _found = sound_find(_sound);
  for (var i = 0; i < array_length(_found); i++) {
    if (_found[i].player.is_playing(_found[i].id))
      return true;
  }
  return false;
}

/// @function sound_stop(_sound)
/// @desc Stops a sound.
/// @param {String|Struct} _sound Name of a sound, for all that play it, or what sound_play() returned
function sound_stop(_sound) {
  var _found = sound_find(_sound);
  for (var i = 0; i < array_length(_found); i++)
    _found[i].player.stop(_found[i].id);
}

/// @function sound_finish(_sound)
/// @desc Lets a looped sound play to its end instead of starting over. Unlike sound_stop(), this does not cut it
/// off.
/// @param {String|Struct} _sound Name of a sound, for all that play it, or what sound_play() returned
function sound_finish(_sound) {
  var _found = sound_find(_sound);
  for (var i = 0; i < array_length(_found); i++)
    _found[i].player.finish(_found[i].id);
}

/// @function sound_update_pan(_sound)
/// @desc Moves a looped sound to where the calling instance is on the screen now. Call it every step if the
/// instance or the camera can move meanwhile.
/// @self Id.Instance
/// @param {String|Struct} _sound Name of a sound, for all that play it, or what sound_play() returned
function sound_update_pan(_sound) {
  var _found = sound_find(_sound);
  var _pan = sound_get_pan();
  for (var i = 0; i < array_length(_found); i++)
    _found[i].player.set_pan(_found[i].id, _pan);
}

/// @function sound_stop_all()
/// @desc Stops all sound effects and music.
function sound_stop_all() {
  for (var i = 0; i < array_length(global.sound_players); i++)
    global.sound_players[i].stop_all();
  global.sounds_started = [];
}

/// @function sound_stop_effects()
/// @desc Stops all sound effects. Music plays on, and so do looped sounds, whose objects stop them.
function sound_stop_effects() {
  for (var i = 0; i < array_length(global.sounds_started); i++) {
    var _started = global.sounds_started[i];
    if (!_started.loop && string_pos("snd_", _started.sound) == 1)
      sound_stop(_started);
  }
}

/// @function sound_pause(_sound)
/// @desc Pauses a sound.
/// @param {String|Struct} _sound Name of a sound, for all that play it, or what sound_play() returned
function sound_pause(_sound) {
  var _found = sound_find(_sound);
  for (var i = 0; i < array_length(_found); i++)
    _found[i].player.pause(_found[i].id);
}

/// @function sound_resume(_sound)
/// @desc Continues a paused sound.
/// @param {String|Struct} _sound Name of a sound, for all that play it, or what sound_play() returned
function sound_resume(_sound) {
  var _found = sound_find(_sound);
  for (var i = 0; i < array_length(_found); i++)
    _found[i].player.resume(_found[i].id);
}

/// @function sound_set_gain(_sound, _gain, [_time])
/// @desc Changes the volume of a playing sound. The next time it is played, it has its usual volume again.
/// @param {String|Struct} _sound Name of a sound, for all that play it, or what sound_play() returned
/// @param {Real} _gain Volume from 0 to 1
/// @param {Real} [_time] Time to reach it, in milliseconds
function sound_set_gain(_sound, _gain, _time = 0) {
  var _found = sound_find(_sound);
  for (var i = 0; i < array_length(_found); i++)
    _found[i].player.set_gain(_found[i].id, _gain, _time);
}

/// @function sound_get_gain(_sound)
/// @desc Returns the current volume of a playing sound, also while it is changing.
/// @param {String|Struct} _sound Name of a sound, or what sound_play() returned
/// @return {Real} Volume from 0 to 1. 0 if it is not playing
function sound_get_gain(_sound) {
  var _found = sound_find(_sound);
  for (var i = 0; i < array_length(_found); i++) {
    if (_found[i].player.is_playing(_found[i].id))
      return _found[i].player.get_gain(_found[i].id);
  }
  return 0;
}

/// @function sound_get_length(_sound)
/// @desc Returns how long a sound is.
/// @param {String} _sound Name of the sound
/// @return {Real} Length in seconds, or -1 if it is not known
function sound_get_length(_sound) {
  return sound_get_player(_sound).get_length(_sound);
}

/// @function sound_update_volumes()
/// @desc Applies the volume settings of the music and sound effects. A volume of 0 is muted.
function sound_update_volumes() {
  for (var i = 0; i < array_length(global.sound_players); i++)
    global.sound_players[i].set_volumes(global.music_vol, global.sfx_vol);
}

/// @function obj_pause_sound(_sound_id, _sound_pause_flag)
/// @desc Pauses a looping sound with the game and resumes it afterwards. Store the result and pass it in
/// again next frame.
/// @param {Struct} _sound_id Sound to work on, as sound_play() returned it
/// @param {Bool} _sound_pause_flag True if the sound is paused
/// @return {Bool} New value of the flag
function obj_pause_sound(_sound_id, _sound_pause_flag) {
  if (_sound_id == noone)
    return false;

  if (global.paused) {
    if (!_sound_pause_flag) {
      sound_pause(_sound_id);
      _sound_pause_flag = true;
    }
  } else {
    if (_sound_pause_flag) {
      sound_resume(_sound_id);
      _sound_pause_flag = false;
    }
  }

  return _sound_pause_flag;
}

/// @function rain_update(_room_index)
/// @desc Stops the rain when Link leaves the first room of the castle, and starts it again when he returns. This is
/// only for the option "SFX Cuts Off BGM", with which the rain silences a part of the music. Without it, the rain
/// is in the whole level.
/// @param {Real} _room_index Index of the room in global.level.Rooms that Link goes to
function rain_update(_room_index) {
  if (global.level.Index != DUNGEON_LEVEL.CASTLE)
    exit;

  if (global.sfx_cuts_bgm && _room_index != global.level.room_index_entrance) {
    if (sound_is_playing(global.rain_sound)) {
      sound_stop(global.rain_sound);
      global.rain_is_cut = true;
    }
  } else if (global.rain_is_cut) {
    global.rain_sound = sound_play(SND_RAIN, true, RAIN_GAIN_INSIDE);
    global.rain_is_cut = false;
  }
}

/// @function poof_sound()
/// @desc Plays the sound of something vanishing in a puff of smoke.
function poof_sound() {
  sound_restart(SND_ARROW_HIT);
  sound_restart(SND_POWDER);
  sound_restart(SND_CANE);
}
