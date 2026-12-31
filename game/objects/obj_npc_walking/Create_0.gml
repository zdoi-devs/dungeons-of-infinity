/// @description obj_npc_walking Create Event - Parent of the NPCs that walk around

event_inherited();

path_x[0] = 0;
path_y[0] = 0;
path = 0;
path_index_to = 0;
path_index_from = 0;
path_nodes = 0;
path_move_speed = 0.25;

spr_up = asset_get_index("spr_" + string_to_snake_case(Name) + "_up");
spr_down = asset_get_index("spr_" + string_to_snake_case(Name) + "_down");
spr_left = asset_get_index("spr_" + string_to_snake_case(Name) + "_left");
spr_right = asset_get_index("spr_" + string_to_snake_case(Name) + "_right");
