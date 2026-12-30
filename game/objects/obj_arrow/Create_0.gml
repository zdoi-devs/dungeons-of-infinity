/// @description obj_arrow Create Event - Arrow shot by Link or an enemy

event_inherited();

travel_speed = 7;

damage = 3;

floor_level = obj_link.floor_level;
floor_level_str = get_floor_level_string(floor_level);

destroy_timer = false;

obj_set_image_speed(0);
alarm[1] = 3;

audio_play_sound_stopall(snd_arrow_shoot);

visible = false;
setup = true;
