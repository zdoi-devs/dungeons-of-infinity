/// @description obj_crystal_end Alarm 4 Event - Start

music_stop();
sound_play(MUS_CRYSTALS);

obj_hud.show_crystals = false;

spawn = true;
start_state = true;

alarm[0] = 250;
alarm[1] = 8;
alarm[2] = 8;
alarm[3] = 8;

alarm[5] = 580;
