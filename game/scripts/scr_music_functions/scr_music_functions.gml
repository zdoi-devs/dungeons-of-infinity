/// @function music_play(_song_index, [_delay])
/// @desc Starts a song, with its intro if it has one. If the song is already playing, it only makes sure that it
/// stays: a running fade to another song turns around.
/// @param {Enum.SONG_INDEX} _song_index Song to play
/// @param {Real} [_delay] Frames to wait before it starts
function music_play(_song_index, _delay = 1) {
  if (obj_music.song_playing_index == _song_index) {
    if (music_get_next_song() != _song_index)
      music_change_song(_song_index);
    exit;
  }

  obj_music.fade = false; // This song replaces what a fade was going to do

  obj_music.song_index_assets = global.music_song_asset[_song_index];

  if (obj_music.song_index_assets.intro != noone) {
    obj_music.song_playing_asset = obj_music.song_index_assets.intro;
    obj_music.song_playing_intro = true;
  } else {
    obj_music.song_playing_asset = obj_music.song_index_assets.main;
    obj_music.song_playing_intro = false;
  }

  obj_music.song_playing_index = _song_index;

  obj_music.alarm[0] = _delay;

  obj_music.state = MUSIC_STATE.WAITING;
}

/// @function music_stop()
/// @desc Stops the current song.
function music_stop() {
  sound_stop(obj_music.song_playing_inst);
  obj_music.song_playing_inst = noone;
  obj_music.fade = false;
  obj_music.state = MUSIC_STATE.STOPPED;
}

/// @function music_get_next_song()
/// @desc Returns the song that plays once a running fade is over.
/// @return {Enum.SONG_INDEX} The song a fade leads to, or the current one
function music_get_next_song() {
  if (obj_music.fade && obj_music.fade_next_song_index != -1)
    return obj_music.fade_next_song_index;

  return obj_music.song_playing_index;
}

/// @function music_change_song(_song_index, [_frames], [_gain])
/// @desc Fades to the song of the place Link goes to. It can be called again at any time, for example if he turns
/// around during the fade: the last call decides which song plays in the end.
/// @param {Enum.SONG_INDEX} _song_index Song to play
/// @param {Real} [_frames] Length of the fade in frames
/// @param {Real} [_gain] Volume from 0 to 1 if this song is already playing. A new song always starts at 1
function music_change_song(_song_index, _frames = SONG_FADE_LEN_CAMERA_TRANSITION, _gain = 1) {
  if (obj_music.song_playing_index != _song_index) {
    music_fade(0, _frames, _song_index);
    exit;
  }

  if (music_get_next_song() != _song_index)
    obj_music.fade = false; // Keep this song instead of changing to another one

  if (obj_music.song_playing_gain != _gain || obj_music.fade || obj_music.state == MUSIC_STATE.WAITING)
    music_fade(_gain, _frames);
}

/// @function music_fade([_fade_to_gain], [_frames], [_next_song_index])
/// @desc Fades the volume of the current song, then optionally starts another one. This replaces a running fade,
/// but a fade that only changes the volume does not stop a change to another song.
/// @param {Real} [_fade_to_gain] Volume to fade to, from 0 to 1
/// @param {Real} [_frames] Length of the fade in frames
/// @param {Enum.SONG_INDEX} [_next_song_index] Song to play afterwards, or -1
function music_fade(_fade_to_gain = 0, _frames = SONG_FADE_LEN_CAMERA_TRANSITION, _next_song_index = -1) {
  if (_next_song_index == obj_music.song_playing_index) {
    music_change_song(_next_song_index, _frames); // It is the current song already, so only bring it back up
    exit;
  }

  if (obj_music.fade) {
    if (_next_song_index == -1 && obj_music.fade_next_song_index != -1)
      exit;
    if (_next_song_index == obj_music.fade_next_song_index && _fade_to_gain == obj_music.fade_to_gain)
      exit; // Some objects ask for the same fade again and again, and it has to end at some point
  }

  if (obj_music.state != MUSIC_STATE.PLAYING && _next_song_index != -1) {
    music_play(_next_song_index, 10); // Nothing to fade out
    exit;
  }

  if (obj_music.state == MUSIC_STATE.STOPPED)
    exit;

  // A song that is about to start does so at full volume, and fades after that
  var _gain = (obj_music.state == MUSIC_STATE.WAITING ? 1 : obj_music.song_playing_gain);

  obj_music.fade_frames = max(_frames, 1);
  obj_music.fade_to_gain = _fade_to_gain;
  obj_music.fade_gain_per_frame = (_fade_to_gain - _gain) / obj_music.fade_frames;
  obj_music.fade_next_song_index = _next_song_index;
  obj_music.fade = true;
}

/// @function _music_set_gain(_new_gain, [_time])
/// @desc Sets the volume of the current song. Only the music system should call this.
/// @param {Real} _new_gain Volume from 0 to 1
/// @param {Real} [_time] Time to reach it, in milliseconds
function _music_set_gain(_new_gain, _time = 0) {
  obj_music.song_playing_gain = clamp(_new_gain, 0, 1);
  sound_set_gain(obj_music.song_playing_inst, obj_music.song_playing_gain, _time);
}

/// @function music_mute(_status)
/// @desc Mutes or unmutes the music.
/// @param {Bool} _status True to mute
function music_mute(_status) {
  obj_music.mute = _status;
  obj_music.mute_enable = true;
}
