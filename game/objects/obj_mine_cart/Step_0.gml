/// @description obj_mine_cart Step Event

PAUSE_IMAGE_EXIT;

if (dir_switch) {
  if (instance_exists(dir_switch_inst)) {
    exit;
  } else {
    dir_switch = false;
    dir_switch_inst = noone;
    dir = dir_switch_next_dir;
  }
}

vx = 0;
vy = 0;

switch (dir) {
  case DIR_LEFT:
    vx = -travel_speed;
    break;
  case DIR_RIGHT:
    vx = travel_speed;
    break;
  case DIR_UP:
    vy = -travel_speed;
    break;
  case DIR_DOWN:
    vy = travel_speed;
    break;
}

var _mine_cart_action_inst = instance_place(x + vx, y + vy, obj_mine_cart_action);
if (_mine_cart_action_inst != noone) {
  switch (_mine_cart_action_inst.action) {
    case "Destroy":
      instance_destroy(id);
      exit;

    case "DirSwitch":
      switch (dir) {
        case DIR_LEFT:
          x = _mine_cart_action_inst.bbox_right;
          // Feather disable once GM2064
          dir_switch_inst = instance_create_layer(x, y, layer, obj_mine_cart_dir_switch, { sprite_index: _mine_cart_action_inst.value1 == DIR_UP ? spr_mine_cart_dir_switch_left_to_up : spr_mine_cart_dir_switch_left_to_down });
          break;

        case DIR_RIGHT:
          x = _mine_cart_action_inst.bbox_left - sprite_width;
          // Feather disable once GM2064
          dir_switch_inst = instance_create_layer(x, y, layer, obj_mine_cart_dir_switch, { sprite_index: _mine_cart_action_inst.value1 == DIR_UP ? spr_mine_cart_dir_switch_right_to_up : spr_mine_cart_dir_switch_right_to_down });
          break;

        case DIR_UP:
          y = _mine_cart_action_inst.bbox_bottom;
          // Feather disable once GM2064
          dir_switch_inst = instance_create_layer(x, y, layer, obj_mine_cart_dir_switch, { sprite_index: _mine_cart_action_inst.value1 == DIR_LEFT ? spr_mine_cart_dir_switch_up_to_left : spr_mine_cart_dir_switch_up_to_right });
          break;

        case DIR_DOWN:
          y = _mine_cart_action_inst.bbox_top - sprite_height;
          // Feather disable once GM2064
          dir_switch_inst = instance_create_layer(x, y, layer, obj_mine_cart_dir_switch, { sprite_index: _mine_cart_action_inst.value1 == DIR_LEFT ? spr_mine_cart_dir_switch_down_to_left : spr_mine_cart_dir_switch_down_to_right });
          break;
      }

      dir_switch = true;
      dir_switch_next_dir = _mine_cart_action_inst.value1;
      exit;
  }
} else {
  x += vx;
  y += vy;
}

switch (dir) {
  case DIR_LEFT:
    sprite_index = spr_mine_cart_left;
    dwarf_sprite = spr_mine_cart_dwarf_left;
    rock_sprite = spr_mine_rocks_h;
    rock_dir_x = -1;
    break;

  case DIR_RIGHT:
    sprite_index = spr_mine_cart_right;
    dwarf_sprite = spr_mine_cart_dwarf_right;
    rock_sprite = spr_mine_rocks_h;
    rock_dir = 1;
    break;

  case DIR_UP:
    sprite_index = spr_mine_cart_up;
    dwarf_sprite = spr_mine_cart_dwarf_up;
    rock_sprite = spr_mine_rocks_v;
    rock_dir_x = 1;
    break;

  case DIR_DOWN:
    sprite_index = spr_mine_cart_down;
    dwarf_sprite = spr_mine_cart_dwarf_down;
    rock_sprite = spr_mine_rocks_v;
    rock_dir_x = 1;
    break;
}
