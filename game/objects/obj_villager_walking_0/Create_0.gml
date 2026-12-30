/// @description obj_villager_walking_0 Create Event - Walking villager for testing

dialogue[0] = text_get("npc.villager_walking_0.placeholder.1");
dialogue[1] = text_get("npc.villager_walking_0.placeholder.2");
dialogue[2] = text_get("npc.villager_walking_0.placeholder.3");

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
