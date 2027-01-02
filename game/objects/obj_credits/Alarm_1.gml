/// @description obj_credits Alarm 1 Event - Return to the title screen

obj_title.music = sound_play(MUS_TITLE_MAIN);
obj_title.alarm[6] = obj_title.credit_start - 200;
instance_destroy(id);
