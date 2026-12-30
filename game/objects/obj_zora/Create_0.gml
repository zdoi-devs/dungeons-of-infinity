/// @description obj_zora Create Event - Zora, who trades gems for prizes

room_index = dungeon_get_room_index(x, y);

light_index = -1;

if (global.challenge_options[CHALLENGE_OPTION.DARKNESS] == CHALLENGE_OPTION_DARKNESS.NO_LIGHTS) {
  light_index = lighting_create_light(room_index, x, y - 8, 1.0, [0.5, 0.5, 0.5]);
  lighting_update_light_visible(room_index, light_index, false);
}

visible = false;

sprite_index = spr_zora_waking1;
alarm[0] = 60;
started = false;
emerged = false;
talking = false;
done = false;
floor_level = get_floor_level_id(x, y);
floor_level_str = get_floor_level_string(floor_level);
y_base = y;
gem_prize = 0;
prize_class = 0;
prize_index = 0;

with (obj_link) {
  facing = DIR_UP;
  link_update_state(LINK_STATE.IDLE);
}
global.paused = true;
