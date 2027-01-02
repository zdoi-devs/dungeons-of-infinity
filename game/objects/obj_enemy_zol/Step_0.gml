/// @description obj_enemy_zol Step Event

event_inherited();

if (knock_back_done || stun_done) {
  enemy_update_state(ENEMY_STATE.WALKING);
}

PAUSE_CHECK;

if (wall_collide_x) {
  dir_x *= -1;
  look_dir *= -1;
}
if (wall_collide_y)
  dir_y *= -1;

switch (state) {
  case ENEMY_STATE.IDLE:

    var _in_enemy_area = false;
    for (var i = 0; i < enemy_areas_in_template; i++) {
      if (point_in_rectangle(obj_link.x, obj_link.y, spawn_areas[# 0, i], spawn_areas[# 1, i], spawn_areas[# 2, i], spawn_areas[# 3, i])) {
        _in_enemy_area = true;
        break;
      }
    }
    if (!obj_link.in_door && _in_enemy_area && !obj_link.cape && point_distance(x, y_base, obj_link.x, obj_link.y) <= 24 && floor_level == obj_link.floor_level)
      enemy_update_state(ENEMY_STATE.WAKE);
    break;

  case ENEMY_STATE.WAKE:
    if (image_index >= image_number - 0.1) {
      enemy_update_state(ENEMY_STATE.JUMPING);
    }
    break;

  case ENEMY_STATE.JUMPING:
    if (jump_landed)
      enemy_update_state(ENEMY_STATE.WALKING);
    break;
}
