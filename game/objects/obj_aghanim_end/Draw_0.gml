/// @description obj_aghanim_end Draw Event

draw_set_alpha(blackout_fade);
draw_set_color(0);
draw_rectangle(obj_camera.X, obj_camera.Y, obj_camera.X2, obj_camera.Y2, false);

draw_set_alpha(1);
draw_set_color(#FFFFFF);

if (end_graphics) {
  var _link_x = obj_camera.X + obj_camera.w_2 - 1;
  var _link_y = obj_camera.Y + obj_camera.h_2 - 1;
  draw_sprite(global.link_spr_holding_item2, 0, _link_x, _link_y);
  draw_sprite(spr_triforce, 0, _link_x, _link_y - 19);

  draw_set_font(global.menu_font);
  draw_set_halign(fa_center);
  var _x = obj_camera.X + 128;
  var _y = obj_camera.Y + 24;
  draw_text(_x, _y, text_get("ending.1"));
  _y += 16;
  draw_text(_x, _y, text_get("ending.2"));
  _y += 80;

  draw_text(_x, _y, text_get("ending.3"));
  _y += 16;
  draw_text(_x, _y, text_get("ending.4"));
  _y += 16;
  draw_text(_x, _y, text_get("ending.5"));
  _y += 32;

  draw_text(_x, _y, text_get("ending.total_time", [time_str(global.time_playing_total_end)]));
  if (global.speedrun) {
    _y += 16;
    draw_text(_x, _y, text_get("ending.version", [VERSION]));
  }

  draw_set_alpha(end_graphics_fade);
  draw_set_color(0);
  draw_rectangle(obj_camera.X, obj_camera.Y, obj_camera.X2, obj_camera.Y2, false);
}

if (exiting) {
  draw_set_alpha(exit_fade);
  draw_set_color(0);
  draw_rectangle(obj_camera.X, obj_camera.Y, obj_camera.X2, obj_camera.Y2, false);
}

draw_set_alpha(1);
draw_set_color(#FFFFFF);
