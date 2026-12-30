/// @description obj_crystal_switch Step Event

if (hit && !visible) {
  hit = false;
  exit;
}

if (hit && !hit_pause) {
  global.level.switch_block_active_color = global.level.switch_block_active_color ^^ 1;
  with (obj_switch_block)
    toggle = true;
  hit = false;
  hit_pause = true;
  alarm[0] = 25;
  audio_play_sound(snd_crystal_hit, 1, false);
}

if (light_id == -1)
  exit;

if (image_index != global.level.switch_block_active_color) {
  crystal_update_light_color();
}
