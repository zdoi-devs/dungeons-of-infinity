/// @description obj_enemy_octorok Step Event

event_inherited();

if (knock_back_done || stun_done) {
  dir = dir_face_link();
  enemy_update_state(ENEMY_STATE.SHOOTING);
}

PAUSE_CHECK;

switch (state) {
  case ENEMY_STATE.WALKING:

    if (wall_collide_x)
      octorok_update_dir(dir == DIR_LEFT ? DIR_RIGHT : DIR_LEFT);
    if (wall_collide_y)
      octorok_update_dir(dir == DIR_UP ? DIR_DOWN : DIR_UP);

    break;
}
