/// @description obj_villager_desert_man Create Event - Desert man in the village

event_inherited();

path_x[0] = x;
path_y[0] = y;
path_x[1] = x + 56;
path_y[1] = y;
path_x[2] = x + 56;
path_y[2] = y - 48;
path_x[3] = x + 56;
path_y[3] = y + 48;
path_x[4] = x - 56;
path_y[4] = y;
path_x[5] = x - 56;
path_y[5] = y - 48;

path = [0, 1, 2, 1, 3, 1, 4, 5, 4];
path_nodes = array_length(path);

npc_set_next_path_index();
npc_update_state(NPC_STATE.IDLE);
alarm[0] = irandom_range(1, 60);
