/// @function sound_asset_play(_sound, _loop, _gain, _priority, _options)
/// @desc Plays a sound asset. Only the sound system should call this; use sound_play() instead.
/// @param {String} _sound Name of the sound, which is also the name of its asset
/// @param {Bool} _loop True to loop it
/// @param {Real} _gain Volume from 0 to 1
/// @param {Real} _priority Priority of the sound
/// @param {Struct} _options Not used: sound assets are played as they are
/// @return {Id.Sound} The playing sound, or noone
function sound_asset_play(_sound, _loop, _gain, _priority, _options) {
  var _asset = asset_get_index(_sound);
  if (!audio_exists(_asset)) {
    show_debug_message("Sound without an asset: " + _sound);
    return noone;
  }

  var _id = audio_play_sound(_asset, _priority, _loop, _gain);
  return _id < 0 ? noone : _id;
}

/// @function sound_asset_finish(_id)
/// @desc Lets a looped sound asset play to its end instead of starting over.
/// @param {Id.Sound} _id The playing sound
function sound_asset_finish(_id) {
  audio_sound_loop(_id, false);
}

/// @function sound_asset_set_pan(_id, _pan)
/// @desc Does nothing: sound assets are played as they are.
/// @param {Id.Sound} _id The playing sound
/// @param {Real} _pan From -1 (left) to 1 (right)
function sound_asset_set_pan(_id, _pan) {
}

/// @function sound_asset_get_length(_sound)
/// @desc Returns how long a sound asset is.
/// @param {String} _sound Name of the sound
/// @return {Real} Length in seconds, or -1 if it is not known
function sound_asset_get_length(_sound) {
  var _asset = asset_get_index(_sound);
  return audio_exists(_asset) ? audio_sound_length(_asset) : -1;
}

/// @function sound_asset_set_volumes(_music, _sfx)
/// @desc Applies the volume settings to all sound assets.
/// @param {Real} _music Volume of the music from 0 to 1
/// @param {Real} _sfx Volume of the sound effects from 0 to 1
function sound_asset_set_volumes(_music, _sfx) {
  var _gain = global.sound_gain * global.sound_master_gain;
  audio_group_set_gain(audiogroup_Music, _music * _gain, 0);
  audio_group_set_gain(audiogroup_SFX, _sfx * _gain, 0);
}
