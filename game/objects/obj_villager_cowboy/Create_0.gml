/// @description obj_villager_cowboy Create Event - Cowboy in the village

event_inherited();

path_x[0] = x;
path_y[0] = y;
path_x[1] = x;
path_y[1] = y - 96;
path_x[2] = x - 80;
path_y[2] = y - 96;

path = [0, 1, 2, 1];
path_nodes = array_length(path);

npc_set_next_path_index();
npc_update_state(NPC_STATE.IDLE);
alarm[0] = irandom_range(1, 60);
