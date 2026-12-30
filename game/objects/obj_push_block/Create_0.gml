/// @description obj_push_block Create Event - Block Link can push

event_inherited();

room_index = dungeon_get_room_index(x, y);
action = SWITCH_ACTION.NONE;
hidden_obj_inst = noone;
block_projectiles = false;
block_items = false;

tmid = -1;
