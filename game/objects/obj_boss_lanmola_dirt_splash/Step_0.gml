/// @description obj_boss_lanmola_dirt_splash Step Event

image_speed = (global.paused || alttp_visuals ? 0 : 1);
if (global.paused)
  exit;

timer--;
if (alttp_visuals)
  image_index = 3 - ((timer div LANMOLA_SPLASH_FRAME_TIME) mod 4);

if (timer <= 0) {
  // Without the logic, the Lanmola removes it, so show the images again until then
  if (alttp_logic)
    instance_destroy(id);
  else
    timer = 4 * LANMOLA_SPLASH_FRAME_TIME;
}
