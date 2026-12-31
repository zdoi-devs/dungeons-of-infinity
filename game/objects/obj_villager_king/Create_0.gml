/// @description obj_villager_king Create Event - King in the village

event_inherited();

room_index = dungeon_get_room_index(x, y);

light_index = lighting_create_light(room_index, x + 16, y + 16, 1.0, [0.8, 0.8, 0.8]);
lighting_update_light_rgb(room_index, light_index, [0.0, 0.0, 0.0]);

layer = layer_get_id("Objs_Upper");
floor_level = UPPER_LOWER;

item_holding = ITEM_CLASS.SPECIAL_KEY;

hover_frame = 0;
hover_y = 0;

alpha = 0;
awake_init = false;
reveal = false;
revealed = false;
sleep = false;
sleep_done = false;
dialogue_ignore = true;
