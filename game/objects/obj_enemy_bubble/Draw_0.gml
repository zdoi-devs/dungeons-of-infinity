/// @description obj_enemy_bubble Draw Event

enemy_pixel_render(,,, state != ENEMY_STATE.WALKING);

for (var i = 0; i < 4; i++) {
  var _x = lengthdir_x(5, bubble_angle[i]);
  var _y = lengthdir_y(5, bubble_angle[i]);
  draw_sprite(sprite_index, 1, x + _x, y + _y);
}

draw_sprite(sprite_index, 0, x, y);

shader_reset();

