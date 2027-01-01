/// @description obj_boomerang Create Event - Boomerang thrown by Link or an enemy

event_inherited();

travel_speed = 5;

v = 0;

floor_level = obj_link.floor_level;
floor_level_str = get_floor_level_string(floor_level);

thrown = false;

hit_enemy = false;

rot = 0;

sound_paused = false;
sound_inst = noone;

obj_set_image_speed(0);

flip = false;
switch (obj_link.facing) {
  case DIR_UP:
    x = obj_link.x - 9;
    obj_set_y(obj_link.y - 16);
    flip = true;
    break;
  case DIR_DOWN:
    x = obj_link.x + 10;
    obj_set_y(obj_link.y - 14);
    break;
  case DIR_LEFT:
    x = obj_link.x + 7;
    obj_set_y(obj_link.y - 15);
    break;
  case DIR_RIGHT:
    x = obj_link.x - 7;
    obj_set_y(obj_link.y - 15);
    flip = true;
    break;
}
x = floor(x);
obj_set_y(floor(y_base));

var _key_up = input_check("up");
var _key_down = input_check("down");
var _key_left = input_check("left");
var _key_right = input_check("right");

if (!_key_left && !_key_right && !_key_up && !_key_down) {
  switch (obj_link.facing) {
    case DIR_UP:
      vy = -travel_speed;
      break;
    case DIR_DOWN:
      vy = travel_speed;
      break;
    case DIR_LEFT:
      vx = -travel_speed;
      break;
    case DIR_RIGHT:
      vx = travel_speed;
      break;
  }
} else {
  var _x_dir = _key_right - _key_left;
  var _y_dir = _key_down - _key_up;
  var _dir = point_direction(x, y_base, x + _x_dir, y_base + _y_dir);
  // Not sure why, when 45 degrees, the Speed seems much less. vx & vy are calculated properly. So add more speed when going diagonal
  var _adjusted_speed = travel_speed + (_x_dir != 0 && _y_dir != 0 ? 1.5 : 0);
  vx = lengthdir_x(_adjusted_speed, _dir);
  vy = lengthdir_y(_adjusted_speed, _dir);
}

a = -0.125;
ax = sign(vx) * a;
ay = sign(vy) * a;

starting_vx_sign = sign(vx);
starting_vy_sign = sign(vy);

obj_collide_delay = false;
returning = false;

outside_room_destroy = false;

// Whether it flies like in A Link to the Past. Changing the option only affects the next throw
is_alttp = global.alttp_boomerang;
if (is_alttp)
  boomerang_start_alttp();
