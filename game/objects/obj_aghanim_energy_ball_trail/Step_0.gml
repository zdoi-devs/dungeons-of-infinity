/// @description obj_aghanim_energy_ball_trail Step Event

PAUSE_IMAGE;

var i = (image_index * 0.1);
switch (obj_boss_aghanim.energy_ball_pal_index) {
  case 0:
    lighting_update_light_rgb(room_index, light_index, [1.3 - i, 0.9 - i, 0.5 - i]);
    break;
  case 1:
    lighting_update_light_rgb(room_index, light_index, [0.5 - i, 1.1 - i, 1.6 - i]);
    break;
}

lighting_update_light_radius(room_index, light_index, 0.6 - i);
