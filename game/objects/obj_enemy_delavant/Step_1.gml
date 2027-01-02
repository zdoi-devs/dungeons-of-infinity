/// @description obj_enemy_delavant Begin Step Event

switch (state) {
  case ENEMY_STATE.SHOOTING:
    if (distance_to_object(obj_link) <= 16) {
      var _angle = point_direction(obj_link.x, obj_link.y - 6, x, y);
      obj_link.x += lengthdir_x(0.2, _angle);
      obj_link.y += lengthdir_y(0.2, _angle);
    }
    break;
}
