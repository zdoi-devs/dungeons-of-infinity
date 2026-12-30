/// @function music_play(_song_index, [_delay])
/// @desc Starts a song, with its intro if it has one. Does nothing if the song is already playing.
/// @param {Enum.SONG_INDEX} _song_index Song to play
/// @param {Real} [_delay] Frames to wait before it starts
function music_play(_song_index, _delay = 1) {
  if (obj_music.song_playing_index == _song_index)
    exit; // That song index is already playing, so exit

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
  audio_stop_sound(obj_music.song_playing_inst);
  obj_music.song_playing_inst = noone;
  obj_music.fade = false;
  obj_music.state = MUSIC_STATE.STOPPED;
}

/// @function music_fade([_fade_to_gain], [_frames], [_next_song_index])
/// @desc Fades the volume of the current song, then optionally starts another one.
/// @param {Real} [_fade_to_gain] Volume to fade to, from 0 to 1
/// @param {Real} [_frames] Length of the fade in frames
/// @param {Enum.SONG_INDEX} [_next_song_index] Song to play afterwards, or -1
function music_fade(_fade_to_gain = 0, _frames = SONG_FADE_LEN_CAMERA_TRANSITION, _next_song_index = -1) {
  if (obj_music.fade)
    exit; // Song is already fading so exit and let it finish

  obj_music.fade_frames = max(_frames, 1);
  obj_music.fade_to_gain = _fade_to_gain;
  var _gain_diff = _fade_to_gain - obj_music.song_playing_gain;
  obj_music.fade_gain_per_frame = _gain_diff / _frames;
  obj_music.fade_next_song_index = _next_song_index;
  obj_music.fade = true;
}

/// @function _music_set_gain(_new_gain, [_time])
/// @desc Sets the volume of the current song. Only the music system should call this.
/// @param {Real} _new_gain Volume from 0 to 1
/// @param {Real} [_time] Time to reach it, in milliseconds
function _music_set_gain(_new_gain, _time = 0) {
  obj_music.song_playing_gain = clamp(_new_gain, 0, 1);
  audio_sound_gain(obj_music.song_playing_inst, obj_music.song_playing_gain, _time);
}

/// @function music_mute(_status)
/// @desc Mutes or unmutes the music.
/// @param {Bool} _status True to mute
function music_mute(_status) {
  obj_music.mute = _status;
  obj_music.mute_enable = true;
}
