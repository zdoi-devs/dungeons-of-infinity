/// @description obj_waterfall Create Event - Waterfall

// Feather disable GM2064
room_index = dungeon_get_room_index(x, y);
floor_level = get_floor_level_id(x, y);

sound_id = noone; // Starts when Link comes near, as only one waterfall can be heard
sound_paused = true;
sound_playing = false;
sound_fade_in = false;
link_leaving_house = false;

color = (global.level.Index == DUNGEON_LEVEL.MINES ? 1 : 0);

// Clear ceiling
for (var i = 0; i < W / 8; i++) {
  var _tile_x = x + (i * 8);
  tilemap_set_at_pixel(global.tmid_tiles_ceiling, 0, _tile_x, y);
  tilemap_set_at_pixel(global.tmid_tiles_ceiling, 0, _tile_x, y + 8);
}

H -= sprite_get_height(spr_waterfall_base);

base_inst = instance_create_layer(x, y + H, "ObjsFloor_Lower", obj_waterfall_base, { W: W, H: H, color: color });
