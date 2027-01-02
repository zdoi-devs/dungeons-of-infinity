/// @description obj_enemy_hinox Step Event

event_inherited();

if (knock_back_done || stun_done || pushback_done) {
  enemy_update_state(ENEMY_STATE.SHOOTING);
  if (state == ENEMY_STATE.SHOOTING)
    alarm[2] = 15; // Shorten shoot delay if just got hit
}

PAUSE_CHECK;

switch (state) {
  case ENEMY_STATE.WALKING:
  case ENEMY_STATE.RUNNING:
    if (wall_collide_x)
      hinox_update_dir(enemy_wall_collision_new_dir(HORIZONTAL), travel_speed);
    if (wall_collide_y)
      hinox_update_dir(enemy_wall_collision_new_dir(VERTICAL), travel_speed);
    break;

  case ENEMY_STATE.SHOOTING:
    dir = dir_face_link();
    enemy_update_sprite(state);

    break;
}
