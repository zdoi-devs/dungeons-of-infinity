/// @description obj_enemy_soldier_mace Draw Event

enemy_draw_shadow();

enemy_pixel_render(true, spr_enemy_soldier_palette, color_index);

draw_self();

draw_sprite(head_spr, head_index, x, y - 8);

if (dir == DIR_LEFT)
  draw_sprite(spr_soldier_arm, 0, x, y - 6);
if (dir == DIR_RIGHT)
  draw_sprite(spr_soldier_arm_mirrored, 0, x, y - 6);

shader_reset();

obj_draw_in_water();

