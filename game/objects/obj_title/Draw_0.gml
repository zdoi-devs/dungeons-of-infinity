/// @description obj_title Draw Event

draw_set_alpha(lerp(0, 0.65, _brightness));
draw_set_halign(fa_left);
draw_set_font(global.font_small);
draw_set_color(#CCCCCC);
draw_text(8, 212, VERSION);
draw_set_halign(fa_left);
draw_set_color(#FFFFFF);
draw_set_alpha(1.0);
