/// @description obj_boss_armos_c Alarm 1 Event - Still alarm

state = ENEMY_STATE.WAKE;
with (obj_boss_armos)
  enemy_update_state(ENEMY_STATE.WAKE);
sound = sound_play(SND_ARMOS_WAKE, false, 1, 1, 0); // In the center, as this object is at the edge of the room
alarm[2] = alttp_logic ? ARMOS_ALTTP_WAKE_TIME : 90;
