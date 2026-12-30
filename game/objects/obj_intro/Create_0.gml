/// @description obj_intro Create Event - Intro of the game: storm, story and Link's arrival

// Lighting engine might be disabled from the ini file, so save the setting first, then reset it after
g_lighting = global.global_lighting;
global.global_lighting = true;

intro_show_link();

dark_screen_alpha = 1;
draw_dark_screen = true;

created_wall = false;

alarm[0] = 1; // Rain drops
alarm[1] = irandom_range(60, 100); // lighting
alarm[3] = 1; // Rain splashes
alarm[5] = irandom_range(1, 40);

global.rain_sound = audio_play_sound(snd_rain, 1, true, 0.3);

setup = true;

no_more_bombs = false;
no_more_bombs_text = "What!? You ran out of bombs? Your one job was to get into the castle using all these free bombs. If you couldn't figure that out, how will you defeat Agahnim? Well I guess you're stuck now, start a new game and try again Einstein.";
