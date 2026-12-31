/// @description obj_mine_cart_action Alarm 0 Event - Spawn a mine cart

// Feather disable GM2064
var _pos_x = x;
var _pos_y = y;
switch (spawn_dir) {
  case DIR_UP:
    _pos_y -= 20;
    break;
  case DIR_DOWN:
    _pos_y += 20;
    break;
  case DIR_LEFT:
    _pos_x -= 20;
    break;
  case DIR_RIGHT:
    _pos_x += 20;
    break;
}
instance_create_layer(_pos_x, _pos_y, "Objs_" + floor_level_str, obj_mine_cart, { dir: spawn_dir });
alarm[0] = spawn_delay;
