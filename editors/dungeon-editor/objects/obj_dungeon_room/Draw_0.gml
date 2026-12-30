/// @description obj_dungeon_room Draw Event

var _room_array = global.data_dungeons[global.dungeon_class][global.dungeon_index][$ "Rooms"];
if (array_length(_room_array) == 0)
  exit;

draw_self();

var _active_room = _room_array[global.active_room];

var _room_asset = "spr_room_" + string(_active_room[$ "GridW"]) + "x" + string(_active_room[$ "GridH"]);
if (chk_lower_floor.chk_status)
  draw_sprite(asset_get_index(_room_asset + "_lower"), 0, x, y);

// Draw sections
if (_active_room[$ "Section_ID"] > 0) {
  switch (_active_room[$ "Section_WallType"]) {
    case SECTION_WALL_TYPE.RAIL:
      draw_sprite(asset_get_index(_room_asset + "_sections_rails"), _active_room[$ "Section_ID"], x, y);
      break;

    case SECTION_WALL_TYPE.SWITCH_BLOCK:
      pal_swap_set(spr_palette_switch_block, _active_room[$ "Section_Color"], false);
      draw_sprite(asset_get_index(_room_asset + "_sections_switch_blocks_up"), _active_room[$ "Section_ID"], x, y);
      pal_swap_reset();
      break;
  }
}

