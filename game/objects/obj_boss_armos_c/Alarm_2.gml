/// @description obj_boss_armos_c Alarm 2 Event - Shake alarm

state = ENEMY_STATE.JUMPING;
with (obj_boss_armos)
  enemy_update_state(ENEMY_STATE.JUMPING);
shake_offset = 0;
audio_stop_sound(snd_push);
armos_waypoints_set();
