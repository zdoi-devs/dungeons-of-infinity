/// @description obj_wall_light Draw Event

pixel_render(true, true, true, spr_wall_light_pal, palette_index, false, []);

draw_sprite(sprite_index, torches_img_index, x, y);

shader_reset();

if (Status)
  draw_sprite(torches_spr, torches_img_index, torches_spr_x, torches_spr_y);
