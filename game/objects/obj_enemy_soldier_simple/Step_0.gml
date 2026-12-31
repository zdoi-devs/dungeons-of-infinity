/// @description obj_enemy_soldier_simple Step Event

event_inherited();

if (knock_back_done || stun_done) {
  soldier_update_dir(obj_link.cape ? random_dir() : dir_face_link());
  enemy_update_state(ENEMY_STATE.RUNNING);
}

PAUSE_CHECK;

switch (state) {
  case ENEMY_STATE.WALKING:
    if (enemy_link_in_sight(head_dir, sight_offset, sight_dist))
      enemy_update_state(ENEMY_STATE.ALERTED);
  case ENEMY_STATE.RUNNING:
    if (wall_collide_x)
      soldier_update_dir(enemy_wall_collision_new_dir(HORIZONTAL));
    if (wall_collide_y)
      soldier_update_dir(enemy_wall_collision_new_dir(VERTICAL));
    break;
}
