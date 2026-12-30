/// @description obj_villager_sword_man Create Event - Man with a sword in the village

event_inherited();

path_x[0] = x;
path_y[0] = y;
path_x[1] = x + 80;
path_y[1] = y;
path_x[2] = x - 80;
path_y[2] = y;

path = [0, 1, 0, 2];
path_nodes = array_length(path);

npc_set_next_path_index();
npc_update_state(NPC_STATE.IDLE);
alarm[0] = irandom_range(1, 60);
