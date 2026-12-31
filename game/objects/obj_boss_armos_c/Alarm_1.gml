/// @description obj_boss_armos_c Alarm 1 Event - Still alarm

state = ENEMY_STATE.WAKE;
with (obj_boss_armos)
  enemy_update_state(ENEMY_STATE.WAKE);
sound = sound_play(SND_PUSH, true);
alarm[2] = 90;
