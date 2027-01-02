/// @description obj_enemy_kyameron_moving Step Event

event_inherited();

if (!on_water_tile(tmid, x + vx, y)) {
  if (timeout)
    wall_collide_x = true;
  else
    vx *= -1;
}
if (!on_water_tile(tmid, x, y + vy)) {
  if (timeout)
    wall_collide_y = true;
  else
    vy *= -1;
}

if (state == ENEMY_STATE.KNOCK_BACK || (timeout && (wall_collide_x || wall_collide_y))) {
  sound_play(SND_SPLASH);
  instance_destroy(id);
  instance_create_layer(x, y, layer, obj_enemy_kyameron_exploding);
  if (state == ENEMY_STATE.KNOCK_BACK) {
    with (parent_inst)
      alarm[0] = idle_time;
  }
  exit;
}

PAUSE_CHECK;
