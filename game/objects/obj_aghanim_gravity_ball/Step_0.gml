/// @description obj_aghanim_gravity_ball Step Event

event_inherited();

sound_paused = obj_pause_sound(sound, sound_paused);
if (!global.paused)
  sound_update_pan(sound);

if (!init && image_index >= 2) {
  init = true;
}

if (init) {
  switch (obj_boss_aghanim.alarm[6]) {
    default:
      image_index = clamp(image_index, 2, 4);
      break;
    case 5:
    case 4:
    case 3:
      image_index = 1;
      break;
    case 2:
    case 1:
    case 0:
      image_index = 0;
      break;
  }
}

switch (obj_boss_aghanim.energy_ball_pal_index) {
  case 0:
    lighting_update_light_rgb(room_index, light_index1, [1.3, 0.9, 0.5]);
    lighting_update_light_rgb(room_index, light_index2, [1.0, 0.6, 0.3]);
    lighting_update_light_rgb(room_index, light_index3, [1.0, 0.6, 0.3]);
    break;
  case 1:
    lighting_update_light_rgb(room_index, light_index1, [0.5, 1.1, 1.6]);
    lighting_update_light_rgb(room_index, light_index2, [0.4, 0.7, 1.2]);
    lighting_update_light_rgb(room_index, light_index3, [0.4, 0.7, 1.2]);
    break;
}
