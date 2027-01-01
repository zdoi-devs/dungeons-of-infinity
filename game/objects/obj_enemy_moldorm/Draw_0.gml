/// @description obj_enemy_moldorm Draw Event

enemy_pixel_render();

if (alttp_visuals) {
  mini_moldorm_draw_alttp();
  shader_reset();
  exit;
}

draw_sprite(spr_enemy_moldorm_tail, 0, tail_x, tail_y);
draw_sprite(spr_enemy_moldorm_body, 0, body_x, body_y);

draw_self();

draw_sprite(spr_enemy_moldorm_eye, 0, x + lengthdir_x(5, dir + 30), y + lengthdir_y(5, dir + 30));
draw_sprite(spr_enemy_moldorm_eye, 0, x + lengthdir_x(5, dir - 30), y + lengthdir_y(5, dir - 30));

shader_reset();
