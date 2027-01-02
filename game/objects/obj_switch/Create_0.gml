/// @description obj_switch Create Event - Parent of all switches

floor_level = get_floor_level_id(x, y);
floor_level_str = get_floor_level_string(floor_level);
hidden_obj_inst = noone;
action = SWITCH_ACTION.NONE;
activated = false;
activated_done = false;
