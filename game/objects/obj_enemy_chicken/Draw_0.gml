/// @description obj_enemy_chicken Draw Event

if (!picked_up)
  draw_sprite(spr_shadow_large, 0, x, y_base);

enemy_pixel_render();

draw_sprite_ext(sprite_index, image_index, x, y, dir, 1, 0, c_white, 1);

if (scared && state != ENEMY_STATE.FROZEN && state != ENEMY_STATE.STONE)
  draw_sprite(spr_enemy_chicken_sweat, image_index, x, y - 18);

shader_reset();
