/// @function section_buttons_toggle_active(_state, _switch_blocks)
/// @desc Shows or hides the buttons that change the selected section.
/// @param {Bool} _state True to show the buttons
/// @param {Bool} _switch_blocks True when the section can use rails and switch blocks
function section_buttons_toggle_active(_state, _switch_blocks) {
  obj_dungeon_grid.btn_section_rail.visible = _state && _switch_blocks;
  for (var i = 0; i < 2; i++)
    obj_dungeon_grid.btn_section_switch_block[i].visible = _switch_blocks;
  obj_dungeon_grid.btn_section_delete.visible = _state;
}

/// @function section_buttons_refresh()
/// @desc Updates the section buttons to match the active room.
function section_buttons_refresh() {
  if (array_length(global.data_dungeons[global.dungeon_class][global.dungeon_index][$ "Rooms"]) == 0)
    exit;

  var _on_color = make_color_rgb(30, 100, 30);
  var _off_color = make_color_rgb(30, 60, 120);

  var _active_room_section = global.data_dungeons[global.dungeon_class][global.dungeon_index][$ "Rooms"][global.active_room][$ "Section_ID"];

  var _room = global.data_dungeons[global.dungeon_class][global.dungeon_index].Rooms[global.active_room];
  var _room_size = room_size_index(_room.GridW, _room.GridH);

  for (var i = 1; i <= 30; i++) {
    obj_dungeon_grid.btn_section[i].visible = false;

    if (global.dungeon_class != DUNGEON_CLASS.SPECIAL) {
      switch (_room_size) {
        case ROOM_SIZE._1X1:
          obj_dungeon_grid.btn_section[i].visible = true;
          break;

        case ROOM_SIZE._1X2:
          if (i <= 3 || (i >= 6 && i <= 12) || i == 17 || i == 18) {
            obj_dungeon_grid.btn_section[i].visible = true;
          }
          break;

        case ROOM_SIZE._2X1:
          if (i == 1 || (i >= 3 && i <= 6) || i == 8 || (i >= 13 && i <= 16) || i == 19 || i == 20) {
            obj_dungeon_grid.btn_section[i].visible = true;
          }
          break;
      }
    }

    if (i == _active_room_section) {
      obj_dungeon_grid.btn_section[i].button_sprite = spr_buttons_room_sections_on;
      obj_dungeon_grid.btn_section[i].color = (global.section_active ? _on_color : _off_color);
    } else {
      obj_dungeon_grid.btn_section[i].button_sprite = spr_buttons_room_sections_off;
      obj_dungeon_grid.btn_section[i].color = _off_color;
    }
  }

  section_buttons_toggle_active(global.section_active && _active_room_section > 0, global.section_active && _active_room_section > 0 && _active_room_section < 25);
}
