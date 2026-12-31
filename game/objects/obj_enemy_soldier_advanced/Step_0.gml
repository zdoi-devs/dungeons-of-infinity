/// @description obj_enemy_soldier_advanced Step Event

event_inherited();

if (knock_back_done || pushback_done || stun_done) {
  enemy_update_state(ENEMY_STATE.RUNNING);
  soldier_update_dir(dir_face_link());
}

PAUSE_CHECK;

switch (state) {
  case ENEMY_STATE.STANDING:
    if (enemy_link_in_sight(head_dir, sight_offset, sight_dist))
      enemy_update_state(ENEMY_STATE.ALERTED);
    break;

  case ENEMY_STATE.WALKING:
    if (wall_collide_x) {
      soldier_update_dir(enemy_wall_collision_new_dir(HORIZONTAL));
      soldier_update_weapon_sprite();
    }
    if (wall_collide_y) {
      soldier_update_dir(enemy_wall_collision_new_dir(VERTICAL));
      soldier_update_weapon_sprite();
    }
    if (enemy_link_in_sight(head_dir, sight_offset, sight_dist))
      enemy_update_state(ENEMY_STATE.ALERTED);
    break;

  case ENEMY_STATE.RUNNING:

    soldier_advanced_step_running();

    break;
}

switch (dir) {
  case DIR_LEFT:
  case DIR_RIGHT:
    in_water_spr_w = 20;
    break;

  case DIR_UP:
  case DIR_DOWN:
    in_water_spr_w = 22;
    break;
}
