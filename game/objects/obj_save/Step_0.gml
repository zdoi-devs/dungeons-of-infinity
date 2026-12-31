/// @description obj_save Step Event

if (open) {
  alpha += alpha_speed;
  if (alpha >= 1) {
    alpha = 1;
    open = false;
  }
  exit;
}

if (input_check_pressed("up")) {
  selector_pos--;
  if (selector_pos < 0)
    selector_pos = menu_items - 1;
  audio_play_sound(snd_text, 1, false);
}
if (input_check_pressed("down")) {
  selector_pos++;
  if (selector_pos >= menu_items)
    selector_pos = 0;
  audio_play_sound(snd_text, 1, false);
}

if (input_check_pressed("menu_input")) {
  switch (selector_pos) {
    case 0:
      audio_play_sound(snd_text_done, 1, false);
      quit_to = 1;
      alarm[0] = 15;
      break;

    case 1:
      audio_play_sound(snd_text_done, 1, false);
      quit_to = 2;
      alarm[0] = 15;
      break;
  }
}
