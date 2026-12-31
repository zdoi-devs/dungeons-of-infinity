/// @description obj_boss_armos_c Alarm 2 Event - Shake alarm

state = ENEMY_STATE.JUMPING;
with (obj_boss_armos)
  enemy_update_state(ENEMY_STATE.JUMPING);
shake_offset = 0;
sound_stop(SND_PUSH);
armos_waypoints_set();
