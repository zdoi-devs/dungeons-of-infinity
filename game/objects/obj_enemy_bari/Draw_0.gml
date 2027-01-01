/// @description obj_enemy_bari Draw Event

enemy_draw_shadow();

enemy_pixel_render(true, spr_enemy_bari_pal, Type);

// In A Link to the Past, every other image of the shock is the first one of its movement
if (alttp_visuals && sprite_index == spr_enemy_bari_shock && floor(image_index) == 0)
  draw_sprite(spr_enemy_bari_walking, 0, x, y);
else
  draw_self();

shader_reset();
