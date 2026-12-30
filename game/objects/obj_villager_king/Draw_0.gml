/// @description obj_villager_king Draw Event

if (!reveal && !revealed)
  exit;

pixel_render(true, true, false, noone, 0, false, [],, alpha);

draw_sprite(sprite_index, image_index, x, y + hover_y);

shader_reset();
