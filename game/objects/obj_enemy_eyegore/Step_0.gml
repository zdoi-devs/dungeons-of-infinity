/// @description obj_enemy_eyegore Step Event

event_inherited();

if (knock_back_done || stun_done) {
  enemy_update_state(ENEMY_STATE.WALKING);
  eyegore_update_dir(dir_face_link());
}

PAUSE_CHECK;

switch (state) {
  case ENEMY_STATE.IDLE:
    if (!idle_delay && distance_to_object(obj_link) <= 30 && !obj_link.cape) {
      enemy_update_state(ENEMY_STATE.WAKE);
    }
    break;

  case ENEMY_STATE.WAKE:
    if (image_index >= 2.9) {
      enemy_update_state(ENEMY_STATE.WALKING);
      alarm[1] = 200;
    }
    break;

  case ENEMY_STATE.WALKING:

    if (wall_collide_x)
      eyegore_update_dir(enemy_wall_collision_new_dir(HORIZONTAL));
    if (wall_collide_y)
      eyegore_update_dir(enemy_wall_collision_new_dir(VERTICAL));

    break;

  case ENEMY_STATE.SLEEP:
    if (image_index <= 1) {
      enemy_update_state(ENEMY_STATE.IDLE);
    }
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
