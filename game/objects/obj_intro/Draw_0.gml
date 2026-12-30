/// @description obj_intro Draw Event

var _draw_lightning = !global.global_lighting && obj_link.state != LINK_STATE.DEAD;

if (global.challenge_options[CHALLENGE_OPTION.DARKNESS] >= CHALLENGE_OPTION_DARKNESS.ALL_DARK && g_lighting) {
  if (_draw_lightning) {
    draw_set_color(#FFFFFF);
    draw_set_alpha(0.5);
    draw_rectangle(obj_camera.X, obj_camera.Y, obj_camera.X2, obj_camera.Y2, false);
    draw_set_alpha(1);
  }
} else {
  draw_set_color(_draw_lightning ? #FFFFFF : #000030);
  draw_set_alpha(0.65);
  if (draw_dark_screen)
    draw_rectangle(obj_camera.X, obj_camera.Y, obj_camera.X2, obj_camera.Y2, false);
  draw_set_alpha(1);
}

draw_set_color(#000000);
draw_set_alpha(dark_screen_alpha);
if (draw_dark_screen)
  draw_rectangle(obj_camera.X, obj_camera.Y, obj_camera.X2, obj_camera.Y2, false);
draw_set_alpha(1);
draw_set_color(#FFFFFF);
