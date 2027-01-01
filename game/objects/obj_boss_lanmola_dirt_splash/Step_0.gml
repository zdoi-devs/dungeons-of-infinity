/// @description obj_boss_lanmola_dirt_splash Step Event

if (is_alttp) {
  image_speed = 0;
  if (global.paused)
    exit;
  timer--;
  image_index = 3 - ((timer div LANMOLA_SPLASH_FRAME_TIME) mod 4);
  if (timer <= 0)
    instance_destroy(id);
  exit;
}

image_speed = (global.paused ? 0 : 1);
