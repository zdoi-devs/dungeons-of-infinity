/// @description obj_boss_lanmola Create Event - Head of a Lanmola

event_inherited();

ignore_walls = true;
knock_back_enabled = false;
knock_back_ignore_z_rule = true;
knock_back_ignore_destroy = true;
start_x = x;
start_y = y;
turn_angle = 0; // The angle as one of the 16 of A Link to the Past

if (obj_boss_lanmola_c.alttp_logic) {
  lanmola_leap_init();
  enemy_update_state(ENEMY_STATE.JUMPING);
  exit;
}

path = choose(path_lanmola_1, path_lanmola_2, path_lanmola_3);

// Calculate good angles and store them in a list
var _angle_list = ds_list_create();
var _angle_multiples = 5;
var _angle_divs = floor(360 / _angle_multiples);

var _max_distance;
for (var i = 0; i < _angle_divs; i++) {
  var _a = i * _angle_multiples;

  // If angle is between 240 and 300, don't add to list, as head movement is too much for those angles
  if (_a >= 240 && _a <= 300)
    continue;

  switch (path) {
    // Max Distance needed for each path

    //****NOTE******:
    // If travel_speed, or vz/time in lanmola_update() under switch(path), or GM Paths change, you have to recalculate the maximums as they depend on those variables.
    // See lanmola_update().
    case path_lanmola_1:
      _max_distance = 107;
      break;
    case path_lanmola_2:
      _max_distance = 122;
      break;
    case path_lanmola_3:
      _max_distance = 52;
      break;
  }

  // For each angle, check if there's a wall collision at that distance. If so, don't add
  _max_distance += 24; // Add a bit of buffer

  if (collision_line(start_x, start_y, start_x + lengthdir_x(_max_distance, _a), start_y + lengthdir_y(_max_distance, _a), obj_wall, false, true) == noone) {
    ds_list_add(_angle_list, _a);
  }
}

if (ds_list_empty(_angle_list)) {
  // If the list is empty, it's most likely because the point is in the centre and the longer distance paths would always touching a wall, so no angles were added.
  // So pick the short path since it will always be ok from the centre, and put back angles in list
  path = path_lanmola_3;
  for (var i = 0; i < _angle_divs; i++) {
    var _a = i * _angle_multiples; // Only use multiples of 5 degrees
    if (_a >= 240 && _a <= 300)
      continue;
    ds_list_add(_angle_list, _a);
  }
}

var _random_angle = irandom(ds_list_size(_angle_list) - 1);
start_angle = _angle_list[| _random_angle];

ds_list_destroy(_angle_list);

angle = start_angle;
travel_speed = 0.75;
start_vx = lengthdir_x(travel_speed, angle);
start_vy = lengthdir_y(travel_speed, angle);
vx = start_vx;
vy = start_vy;
time = 0;
section_count = 0;
section_spawn_time = 8;
destroy_self = false;
alarm[0] = section_spawn_time;

enemy_update_state(ENEMY_STATE.JUMPING);
