/// @description obj_rain_drop Create Event - Rain drop in the intro

floor_level = get_floor_level_id(x, y);

vx = -3;
vy = 8;

sprite_index = (global.challenge_options[CHALLENGE_OPTION.DARKNESS] == CHALLENGE_OPTION_DARKNESS.NO_LIGHTS ? spr_rain_drop_no_lights : spr_rain_drop);
