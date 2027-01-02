/// @description obj_enemy_skeleton Step Event

// Feather disable GM2064
event_inherited();

if (knock_back_done || stun_done) {
  switch (Type) {
    case 0:
      next_dir = dir_face_link();
      enemy_update_state(ENEMY_STATE.WALKING);
      break;
    case 1:
      enemy_update_state(ENEMY_STATE.SHOOTING);
      break;
  }
}

PAUSE_CHECK;

if (state != ENEMY_STATE.JUMPING && obj_link.action[ACTION_KEY.SWORD] && floor_level == obj_link.floor_level && !obj_link.cape) {
  if (distance_to_object(obj_sword) <= 9)
    enemy_update_state(ENEMY_STATE.JUMPING);
}

switch (state) {
  case ENEMY_STATE.WALKING:
    if (wall_collide_x)
      skeleton_update_dir(enemy_wall_collision_new_dir(HORIZONTAL));
    if (wall_collide_y)
      skeleton_update_dir(enemy_wall_collision_new_dir(VERTICAL));
    break;

  case ENEMY_STATE.JUMPING:
    if (jump_landed) {
      sound_play(SND_THUMP);
      switch (Type) {
        case 0:
          enemy_update_state(ENEMY_STATE.STANDING);
          break;
        case 1:
          enemy_update_state(obj_link.cape ? ENEMY_STATE.STANDING : ENEMY_STATE.SHOOTING);
          break;
      }
      layer = walking_layer;
    }
    break;

  case ENEMY_STATE.SHOOTING:
    if (shoot) {
      obj_set_image_speed(0);
      switch (image_index) {
        case 0:
          image_index = 1;
          break;
        case 1:
          image_index = 0;
          break;
        case 2:
          sprite_index = spr_enemy_skeleton_body_walking_left;
          image_index = 1;
          break;
        case 3:
          sprite_index = spr_enemy_skeleton_body_walking_right;
          image_index = 1;
          break;
      }
      instance_create_layer(x, y - 4, "ObjsHigher_" + get_floor_level_string(x, y), obj_bone, { floor_level: floor_level, color_index: Type });
      alarm[1] = 30;
      shoot = false;
    }
    break;
}
