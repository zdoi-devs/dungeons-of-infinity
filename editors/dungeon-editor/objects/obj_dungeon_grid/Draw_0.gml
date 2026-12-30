/// @description obj_dungeon_grid Draw Event - Draws the rooms, doors, sections and objects of the grid

var _rooms = dungeon_grid_draw_labels();

// Draw grid rooms

for (var _room_index = 0; _room_index < _rooms; _room_index++) {
  var _room_grid_x = global.data_dungeons[global.dungeon_class][global.dungeon_index].Rooms[_room_index].GridX;
  var _room_grid_y = global.data_dungeons[global.dungeon_class][global.dungeon_index].Rooms[_room_index].GridY;
  var _room_grid_w = global.data_dungeons[global.dungeon_class][global.dungeon_index].Rooms[_room_index].GridW;
  var _room_grid_h = global.data_dungeons[global.dungeon_class][global.dungeon_index].Rooms[_room_index].GridH;
  var _rsi = room_size_index(_room_grid_w, _room_grid_h);

  // Draw base room
  var _room_x = _room_grid_x * global.room_button_w;
  var _room_y = 1200 + (_room_grid_y * global.room_button_w);
  var _col = (_room_index == global.active_room ? c_lime : c_white);
  draw_sprite_ext(asset_get_index("spr_grid_room_" + string(_room_grid_w) + "x" + string(_room_grid_h) + "_upper"), 0, _room_x, _room_y, 1, 1, 0, _col, 1);

  var _room_button_index = get_room_button_index_from_room_index(_room_index);
  if (room_buttons[_room_button_index].LowerFloor)
    draw_sprite_ext(asset_get_index("spr_grid_room_" + string(_room_grid_w) + "x" + string(_room_grid_h) + "_lower"), 0, _room_x, _room_y, 1, 1, 0, _col, 1);

  dungeon_grid_draw_doors(_room_index, _rsi, _room_x, _room_y);

  if (chk_show_room_indexes.chk_status) {
    dungeon_grid_draw_room_index(_room_index, _room_grid_w, _room_grid_h, _room_x, _room_y);
  } else {
    // Draw section
    var _section_id = global.data_dungeons[global.dungeon_class][global.dungeon_index][$ "Rooms"][_room_index][$ "Section_ID"];

    // These will be used below when drawing the objects

    if (_section_id > 0) {
      var _section_type = global.data_dungeons[global.dungeon_class][global.dungeon_index][$ "Rooms"][_room_index][$ "Section_WallType"];

      if (_section_type == SECTION_WALL_TYPE.RAIL)
        var _section_color = c_grey;
      else
        var _section_color = switch_block_colors[global.data_dungeons[global.dungeon_class][global.dungeon_index][$ "Rooms"][_room_index][$ "Section_Color"]];

      var _grid_room_asset = "spr_grid_room_" + string(_room_grid_w) + "x" + string(_room_grid_h);
      draw_sprite_ext(asset_get_index(_grid_room_asset + "_sections"), _section_id, _room_x, _room_y, 1, 1, 0, _section_color, 1);
    }

    dungeon_grid_draw_special_object(_room_index, _room_grid_w, _room_grid_h, _rsi, _room_x, _room_y, _section_id);
  }
}
