/// @description obj_villager_walking_0 Create Event - Walking villager for testing

dialogue[0] = "Test 123";
dialogue[1] = "Test 456";
dialogue[2] = "Test 789";

event_inherited();

path_x[0] = x;
path_y[0] = y;
path_x[1] = path_x[0] + 64;
path_y[1] = path_y[0];
path_x[2] = path_x[1];
path_y[2] = path_y[1] + 32;

path = [0, 1, 2, 1];
path_nodes = array_length(path);

npc_set_next_path_index();
npc_update_state(NPC_STATE.IDLE);
alarm[0] = 60;
