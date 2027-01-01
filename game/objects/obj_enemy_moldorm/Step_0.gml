/// @description obj_enemy_moldorm Step Event

event_inherited();

if (is_alttp) {
  if (!destroyed)
    mini_moldorm_step_alttp();
  exit;
}

if (hit_started) {
  dir = point_direction(0, 0, vx, vy);
}

if (point_distance(body_x, body_y, x, y) > 9) {
  var _angle = point_direction(x, y, body_x, body_y);
  body_x = x + lengthdir_x(9, _angle);
  body_y = y + lengthdir_y(9, _angle);
}

if (point_distance(tail_x, tail_y, body_x, body_y) > 7) {
  var _angle = point_direction(body_x, body_y, tail_x, tail_y);
  tail_x = body_x + lengthdir_x(7, _angle);
  tail_y = body_y + lengthdir_y(7, _angle);
}

if (destroyed)
  exit;

if (knock_back_done || stun_done) {
  enemy_update_state(ENEMY_STATE.WALKING);
}

PAUSE_CHECK;

if (wall_collide_x || wall_collide_y)
  dir = point_direction(0, 0, vx, vy);

switch (state) {
  case ENEMY_STATE.WALKING:

    vx = lengthdir_x(travel_speed, dir);
    vy = lengthdir_y(travel_speed, dir);

    dir = (dir + (dir_v * 5)) mod 360;

    break;
}
