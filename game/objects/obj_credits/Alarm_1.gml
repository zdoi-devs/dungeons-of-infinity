/// @description obj_credits Alarm 1 Event - Return to the title screen

obj_title.music = audio_play_sound(mus_title_main, 1, false);
obj_title.alarm[6] = obj_title.credit_start - 200;
instance_destroy(id);
