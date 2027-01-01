/// @description obj_boss_lanmola_dirt1 Step Event

sound_paused = obj_pause_sound(sound, sound_paused);

if (alttp_visuals || alttp_logic) {
  image_speed = 0;
  if (global.paused)
    exit;
  image_index = min(floor(timer / image_time), image_number - 1);
  timer++;
  if (timer >= rise_time)
    event_perform(ev_other, ev_animation_end);
  exit;
}

PAUSE_IMAGE;
