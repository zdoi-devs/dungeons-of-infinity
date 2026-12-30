/// @description obj_enemy_beamos Alarm 2 Event - Flash and shoot

flash_color_index++;
if (flash_color_index >= array_length(flash_colors)) {
  flashing = false;
  flash_color_index = 0;
  beamos_laser_reset();
  shooting = true;
  audio_play_sound(snd_beamos_shoot, 1, false);
  alarm[3] = 60;
} else {
  alarm[2] = flash_speed;
}
