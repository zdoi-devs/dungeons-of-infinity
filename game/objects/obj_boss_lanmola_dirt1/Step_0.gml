/// @description obj_boss_lanmola_dirt1 Step Event

sound_paused = obj_pause_sound(sound, sound_paused);

if (is_alttp) {
  image_speed = 0;
  if (global.paused)
    exit;
  image_index = min(timer div LANMOLA_DIRT_RISE_FRAME_TIME, image_number - 1);
  timer++;
  if (timer >= LANMOLA_DIRT_RISE_TIME)
    event_perform(ev_other, ev_animation_end);
  exit;
}

PAUSE_IMAGE;
