/// @description obj_boss_moldorm Alarm 0 Event - Start moving

sound = audio_play_sound(snd_moldorm_skitter, 1, true);
alarm[1] = 30;
enemy_update_state(ENEMY_STATE.WALKING);
