/// @description obj_waterfall End Step Event

if (sound_paused) {
  if ((obj_camera.room_transition != DIR_NONE && global.transition_room_index == room_index) || link_leaving_house) {
    sound_id = sound_play(SND_WATERFALL, true, 0);
    sound_set_gain(sound_id, 0.6, 600);
    sound_fade_in = true;
    sound_paused = false;
    sound_playing = true;
    link_leaving_house = false;
  }
}

if (sound_playing) {
  var _new_gain = clamp(0.5 - (point_distance(x + 8, y + 52, obj_link.x, obj_link.y) / 460), 0, 0.6);
  if (sound_fade_in) {
    if (sound_get_gain(sound_id) >= _new_gain) {
      sound_fade_in = false;
    }
  } else {
    sound_set_gain(sound_id, _new_gain, 0.1);
  }

  if ((obj_camera.room_transition != DIR_NONE && global.transition_room_index != room_index) || obj_link.house_entering) {
    sound_set_gain(sound_id, 0, 600);
    sound_paused = true;
    sound_playing = false;
  }
}
