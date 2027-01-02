/// @description obj_boss_moldorm Alarm 0 Event - Start moving

sound = sound_play(SND_MOLDORM_SKITTER, true);
alarm[1] = 30;
enemy_update_state(ENEMY_STATE.WALKING);
