/// @description obj_curtain Draw Event

with (door_inst)
  lighting_update_light_visible(room_index, floor_light, false);

pixel_render(true, true, false, noone, 0, false, []);

draw_sprite(sprite_index, image_index, x, y);

with (door_inst) {
  if (Status == DOOR_STATUS.OPEN || Status == DOOR_STATUS.CLOSED_HALF || Status == DOOR_STATUS.SECRET_OPEN)
    lighting_update_light_visible(room_index, floor_light, true);
}

shader_reset();

switch (Location) {
  case "Top":
    draw_tile_block(global.tmid_tiles_highest, x, y, beam_tile_x, 0, 2, 1);
    draw_tile_block(global.tmid_tiles_highest, x + 16, y, beam_tile_x, 0, 2, 1);
    break;
  case "Bottom":
    draw_tile_block(global.tmid_tiles_highest, x, y + 24, beam_tile_x, 1, 2, 1);
    draw_tile_block(global.tmid_tiles_highest, x + 16, y + 24, beam_tile_x, 1, 2, 1);
    break;
  case "Left":
    draw_tile_block(global.tmid_tiles_highest, x, y, beam_tile_x + 2, 0, 1, 2);
    draw_tile_block(global.tmid_tiles_highest, x, y + 16, beam_tile_x + 2, 0, 1, 2);
    break;
  case "Right":
    draw_tile_block(global.tmid_tiles_highest, x + 24, y, beam_tile_x + 3, 0, 1, 2);
    draw_tile_block(global.tmid_tiles_highest, x + 24, y + 16, beam_tile_x + 3, 0, 1, 2);
    break;
}

