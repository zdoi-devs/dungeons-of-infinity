/// @description obj_enemy_kodongo Step Event

event_inherited();

if (knock_back_done || stun_done || shock_done) {
  alarm[1] = -1;
  script_pos = 1;
  dir = dir_face_link();

  enemy_update_state(script[# 0, script_pos]);
}

PAUSE_CHECK;

switch (state) {
  case ENEMY_STATE.WALKING:
    if (wall_collide_x)
      kodongo_update_dir(enemy_wall_collision_new_dir(HORIZONTAL));
    if (wall_collide_y)
      kodongo_update_dir(enemy_wall_collision_new_dir(VERTICAL));

    break;

  case ENEMY_STATE.SHOOTING:
    if (Type == 1 && !obj_link.cape) {
      dir = dir_face_link();
      enemy_update_sprite(state);
    }
    break;
}

switch (dir) {
  case DIR_LEFT:
  case DIR_RIGHT:
    in_water_spr_w = 18;
    in_water_spr_y_offset = -2;
    break;

  case DIR_UP:
  case DIR_DOWN:
    in_water_spr_w = 16;
    in_water_spr_y_offset = -3;
    break;
}
