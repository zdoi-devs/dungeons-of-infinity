/// @description obj_map Draw Event

draw_set_alpha(alpha / 2.2);
draw_set_color(c_black);
draw_rectangle(obj_camera.X, obj_camera.Y, obj_camera.X + CAM_W - 1, obj_camera.Y + CAM_H - 1, false);

draw_set_alpha(alpha);
draw_set_color(c_white);

draw_sprite_stretched(sprite_index, 0, frame_x, frame_y, 204, 204);

if (global.map_hidden) {
  draw_set_alpha(1);
  exit;
}

draw_sprite_ext(map_sprite, 0, map_x, map_y, 0.75, 0.75, 0, c_white, alpha);

draw_sprite_ext(link_sprite, 0, map_x, map_y, 0.75, 0.75, 0, c_white, abs(dsin(link_alpha)) * alpha);

draw_set_alpha(1);
