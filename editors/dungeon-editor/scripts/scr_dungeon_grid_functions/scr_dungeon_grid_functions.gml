

/// @function dungeon_grid_draw_room_index(_room_index, _room_grid_w, _room_grid_h, _room_x, _room_y)
/// @desc Draws the index of a room on the grid.
/// @param {Real} _room_index Index of the room
/// @param {Real} _room_grid_w Width of the room in grid cells
/// @param {Real} _room_grid_h Height of the room in grid cells
/// @param {Real} _room_x X position of the room on the grid
/// @param {Real} _room_y Y position of the room on the grid
function dungeon_grid_draw_room_index(_room_index, _room_grid_w, _room_grid_h, _room_x, _room_y) {
  draw_set_color(#c8c8c8);
  draw_set_font(fnt_header);
  var _room_index_str = string(_room_index);
  var _str_w = string_width(_room_index_str);
  var _str_h = string_height(_room_index_str);
  var _str_x = _room_x + (((global.room_button_w * _room_grid_w) - _str_w) / 2) + 2;
  var _str_y = _room_y + (((global.room_button_w * _room_grid_h) - _str_h) / 2) + 2;
  draw_text(_str_x, _str_y, _room_index_str);
}

/// @function dungeon_grid_draw_special_object(_room_index, _room_grid_w, _room_grid_h, _rsi, _room_x, _room_y, _section_id)
/// @desc Draws the special object of a room on the grid.
/// @param {Real} _room_index Index of the room
/// @param {Real} _room_grid_w Width of the room in grid cells
/// @param {Real} _room_grid_h Height of the room in grid cells
/// @param {Enum.ROOM_SIZE} _rsi Size of the room
/// @param {Real} _room_x X position of the room on the grid
/// @param {Real} _room_y Y position of the room on the grid
/// @param {Real} _section_id Section of the room, or 0
function dungeon_grid_draw_special_object(_room_index, _room_grid_w, _room_grid_h, _rsi, _room_x, _room_y, _section_id) {
  // Draw Objects
  var _special_obj = global.data_dungeons[global.dungeon_class][global.dungeon_index].Rooms[_room_index].SpecialObj;
  var _special_obj_section = global.data_dungeons[global.dungeon_class][global.dungeon_index].Rooms[_room_index].SpecialObjSection;

  if (_special_obj != 0) {
    if (_special_obj_section == 0) {
      switch (_section_id) {
        case 21:
          _special_obj_section = 8;
          break;
        case 22:
          _special_obj_section = 6;
          break;
        case 23:
          _special_obj_section = 3;
          break;
        case 24:
          _special_obj_section = 1;
          break;
        case 25:
          _special_obj_section = 2;
          break;
        case 26:
          _special_obj_section = 4;
          break;
        case 27:
          _special_obj_section = 8;
          break;
        case 28:
          _special_obj_section = 6;
          break;
        case 29:
          _special_obj_section = 3;
          break;
        case 30:
          _special_obj_section = 1;
          break;
      }
    }

    switch (_special_obj) {
      case SPECIAL_OBJECT.KEY:
        var _spr_index = spr_key;
        break;

      case SPECIAL_OBJECT.SPECIAL_ROOM:
        var _spr_index = spr_special_room;
        break;

      case SPECIAL_OBJECT.CRYSTAL:
        var _spr_index = spr_crystal;
        break;

      case SPECIAL_OBJECT.DOOR_SWITCH:
        var _spr_index = spr_door_switch;
        break;

      case SPECIAL_OBJECT.WARP:
        var _spr_index = spr_warp;
        break;

      case SPECIAL_OBJECT.BOSS:
        var _spr_index = spr_boss;
        break;

      case SPECIAL_OBJECT.HOUSE:
        var _spr_index = spr_house;
        break;

      case SPECIAL_OBJECT.JAIL:
        var _spr_index = spr_jail;
        break;

      case SPECIAL_OBJECT.JAIL_KEY:
        var _spr_index = spr_jail_key;
        break;

      case SPECIAL_OBJECT.ENEMY_TRAP:
        var _spr_index = spr_enemy_trap;
        break;
    }

    if (_section_id == 0) {
      var _obj_x = _room_x + (32 * _room_grid_w);
      var _obj_y = _room_y + (32 * _room_grid_h);
    } else {
      var _obj_x = _room_x + global.section_obj_coordinates[_rsi][_special_obj_section].x;
      var _obj_y = _room_y + global.section_obj_coordinates[_rsi][_special_obj_section].y;
    }

    var _draw_size = (_section_id == 0 ? 2 : 1);

    draw_sprite_ext(_spr_index, 0, _obj_x, _obj_y, _draw_size, _draw_size, 0, c_white, 1);
  }
}
