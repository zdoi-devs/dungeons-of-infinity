/// @description obj_enemy_zazak Step Event

event_inherited();

if (knock_back_done || stun_done) {
  soldier_update_dir(dir_face_link());
  enemy_update_state(ENEMY_STATE.SHOOTING);
  alarm[2] = 15;
}

PAUSE_CHECK;

switch (state) {
  case ENEMY_STATE.WALKING:
    if (enemy_link_in_sight(head_dir, sight_offset, sight_dist))
      enemy_update_state(ENEMY_STATE.SHOOTING);
    else if (wall_collide_x || wall_collide_y)
      enemy_update_state(ENEMY_STATE.STANDING);
    break;
}

switch (dir) {
  case DIR_LEFT:
  case DIR_RIGHT:
    in_water_spr_w = 18;
    break;

  case DIR_UP:
  case DIR_DOWN:
    in_water_spr_w = 22;
    break;
}
