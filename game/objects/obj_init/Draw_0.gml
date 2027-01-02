/// @description obj_init Draw Event

draw_set_color(#000000);
draw_rectangle(0, 0, 400, 225, false);

if (draw) {
  draw_set_font(global.font_small);
  draw_set_color(#FFFFFF);
  draw_text(20, 20, text_get("menu.loading"));
}
