/// @description obj_enemy_delavant Draw Event

if (state == ENEMY_STATE.IDLE || !is_visible)
  exit;

enemy_pixel_render(true, spr_enemy_delevant_pal, Index);

draw_sprite(sprite_index, image_index, x, y);

shader_reset();

enemy_pixel_render();

if (state == ENEMY_STATE.WAKE || state == ENEMY_STATE.SLEEP)
  draw_sprite(spr_in_sand, global.in_water_img_index, x, y + 4);

shader_reset();
