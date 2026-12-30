/// @description obj_enemy_buzz_blob Step Event

event_inherited();

if (knock_back_done || stun_done || shock_done) {
  enemy_update_state(ENEMY_STATE.WALKING);
  lighting_update_light_visible(room_index, light_index, false);
  buzz_blob_update_dir();
}

PAUSE_CHECK;

switch (state) {
  case ENEMY_STATE.STANDING:
  case ENEMY_STATE.WALKING:
    break;

  case ENEMY_STATE.SHOCK:

    shock_frame = (shock_frame + 0.15);
    shock_pal = floor(shock_frame) mod 3;
    lighting_update_light_radius(room_index, light_index, random_range(0.6, 0.7));
    lighting_update_light_rgb(room_index, light_index, [shock_pal == 1 ? 0.6 : 0.3, shock_pal > 0 ? 0.6 : 0.3, shock_pal == 0 ? 0.6 : 0.3]);
    break;
}
