/// @description obj_rain_splash Create Event - Splash of a rain drop

floor_level = get_floor_level_id(x, y);

sprite_index = (global.challenge_options[CHALLENGE_OPTION.DARKNESS] == CHALLENGE_OPTION_DARKNESS.NO_LIGHTS ? spr_rain_splash_no_lights : spr_rain_splash);
