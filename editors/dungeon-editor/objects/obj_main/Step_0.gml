/// @description obj_main Step Event - Keyboard shortcuts

if (keyboard_check_pressed(vk_f1))
  test(0);
if (keyboard_check_pressed(vk_f2))
  test(1);
if (keyboard_check_pressed(vk_f3))
  test(2);
if (keyboard_check_pressed(vk_f4))
  test(3);

if (keyboard_check(vk_escape))
  game_end();

if (keyboard_check(vk_control) && keyboard_check_pressed(ord("S")))
  dungeons_save();

if (++fps_update_counter mod 30 == 0) {
  fps_shown = fps_real;
  fps_updates++;
  fps_average_addition += fps_shown;
  fps_average = fps_average_addition / fps_updates;
}
