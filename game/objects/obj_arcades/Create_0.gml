/// @description obj_arcades Create Event - Parent of all arcade machines

floor_level = get_floor_level_id(x, y);
floor_level_str = get_floor_level_string(floor_level);

wall_inst = wall_obj_create("ObjsHigher_" + floor_level_str, x - 12, y - 28, 3, 2.5);
wall_inst.floor_level = floor_level;

// Get game name from object
var _obj_name = object_get_name(object_index);
var _str_len = string_length(_obj_name);
var _game_name_pos = string_length("obj_arcade_") + 1;
game_name = string_copy(_obj_name, _game_name_pos, _str_len - _game_name_pos + 1);

mini_screen_sprite = asset_get_index(game_name == "fake" ? "spr_arcade_screen" + string(irandom(3)) : "spr_arcade_screen_" + game_name);

mini_screen_light_id = lighting_create_light(room_index, x, y - 23, 0.35, [1.1, 1.1, 1.1]);

mini_screen_sprite_index = choose(0, 1, 2);
mini_screen_x = x - 6;
mini_screen_y = y - 27;
mini_screen_frames = sprite_get_number(mini_screen_sprite);

alarm[0] = 8;

room_w = 0;
room_h = 0;

game_surface = 0;
sprite_bg = 0;

state = ARCADE_STATE.UN_USED;

link_in_front = false;
game_allowed = true;
