/// @description obj_credits Step Event

if (destroy)
  exit;

if (open) {
  alpha += alpha_speed;
  fx_set_parameter(fx_bw, "g_Intensity", alpha);
  audio_sound_gain(obj_title.music, 0, music_fade_time);
  if (alpha >= 1) {
    alpha = 1;
    open = false;
    audio_stop_sound(obj_title.music);
    alarm[0] = 35;
  }

  exit;
}

text_y -= (text_speed * (input_check("down") ? 2 : 1));
if (text_y < text_y_max)
  text_y = text_y_max;

if (!keyboard_check(vk_alt) && input_check_pressed("menu_input")) {
  close = true;
}

if (close) {
  alpha -= alpha_speed;
  fx_set_parameter(fx_bw, "g_Intensity", alpha);
  audio_sound_gain(music, 0, music_fade_time);
  if (alpha <= 0) {
    audio_stop_sound(music);
    alarm[1] = 25;
    close = false;
    destroy = true;
  }
}
