/// @description obj_boss_armos_c Alarm 1 Event - Still alarm

state = ENEMY_STATE.WAKE;
with (obj_boss_armos)
  enemy_update_state(ENEMY_STATE.WAKE);
sound = audio_play_sound(snd_push, 1, true);
alarm[2] = 90;
