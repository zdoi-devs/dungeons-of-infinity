/// @description obj_fire_ice_tower Alarm 0 Event - Next step of the pattern

for (var _pattern_y = 0; _pattern_y < pattern_h; _pattern_y++) {
  for (var _pattern_x = 0; _pattern_x < pattern_w; _pattern_x++) {
    var _pattern_code = pattern[pattern_index][_pattern_y][_pattern_x];
    if (_pattern_code == 1) {
      var _pos_x = pattern_start_x + (_pattern_x * 16);
      var _pos_y = pattern_start_y + (_pattern_y * 16);
      instance_create_layer(_pos_x, _pos_y, "ObjsHighest", tower_obj);
    }
  }
}

pattern_index++;
alarm[0] = pattern_delay;
if (pattern_index >= patterns) {
  instance_destroy(id);
}
