/// @description obj_dungeon_room Create Event - Large view of the active room, where doors are edited

global.door_instances = array_create(0);

for (var _door_position = 1; _door_position <= 24; _door_position++) {
  var _pos_x = global.door_coordinates[0][_door_position].x - 16;
  var _pos_y = global.door_coordinates[0][_door_position].y - 16;
  var _door_spr;
  switch (_door_position) {
    case 1:
    case 11:
    case 12:
    case 13:
    case 23:
    case 24:
      _door_spr = spr_door_top;
      break;
    case 2:
    case 3:
    case 4:
    case 14:
    case 15:
    case 16:
      _door_spr = spr_door_right;
      break;
    case 5:
    case 6:
    case 7:
    case 17:
    case 18:
    case 19:
      _door_spr = spr_door_bottom;
      break;
    case 8:
    case 9:
    case 10:
    case 20:
    case 21:
    case 22:
      _door_spr = spr_door_left;
      break;
  }
  var _door_inst = instance_create_layer(x + _pos_x, y + _pos_y, "UI", obj_room_door);
  _door_inst.sprite_index = _door_spr;
  _door_inst.W = _door_inst.sprite_width;
  _door_inst.H = _door_inst.sprite_height;
  _door_inst.Position = _door_position;
  _door_inst.depth--;
  array_insert(global.door_instances, _door_position, _door_inst);
}

selected_door = noone;

chk_lower_floor = button_create(x, y + sprite_height + 8, true, "Lower Floor", fnt_button);

