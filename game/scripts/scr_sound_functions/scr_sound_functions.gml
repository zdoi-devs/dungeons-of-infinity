/// @function obj_pause_sound(_sound_id, _sound_pause_flag)
/// @desc Pauses a looping sound with the game and resumes it afterwards. Store the result and pass it in
/// again next frame.
/// @param {Id.Sound} _sound_id Sound to work on
/// @param {Bool} _sound_pause_flag True if the sound is paused
/// @return {Bool} New value of the flag
function obj_pause_sound(_sound_id, _sound_pause_flag) {
  if (_sound_id == noone)
    return false;

  if (global.paused) {
    if (!_sound_pause_flag) {
      audio_pause_sound(_sound_id);
      _sound_pause_flag = true;
    }
  } else {
    if (_sound_pause_flag) {
      audio_resume_sound(_sound_id);
      _sound_pause_flag = false;
    }
  }

  return _sound_pause_flag;
}

/// @function audio_play_sound_stopall(_sound_id, [_priority], [_loop])
/// @desc Restarts a sound, so it never overlaps itself.
/// @param {Id.Sound} _sound_id Sound to work on
/// @param {Real} [_priority] Priority of the sound
/// @param {Bool} [_loop] True to loop it
function audio_play_sound_stopall(_sound_id, _priority = 1, _loop = false) {
  if (audio_is_playing(_sound_id))
    audio_stop_sound(_sound_id);
  audio_play_sound(_sound_id, _priority, _loop);
}

/// @function poof_sound()
/// @desc Plays the sound of something vanishing in a puff of smoke.
function poof_sound() {
  audio_play_sound_stopall(snd_arrow_hit);
  audio_play_sound_stopall(snd_powder);
  audio_play_sound_stopall(snd_cane);
}
