/// @description obj_boss_lanmola_c Create Event - Controls the three Lanmolas

room_x = global.level.Rooms[room_index].x;
room_y = global.level.Rooms[room_index].y;

alarm[0] = irandom_range(160, 240);
alarm[1] = irandom_range(160, 240);
alarm[2] = irandom_range(160, 240);

alarm[6] = 2;

hit = array_create(3);
dirt_splash_inst = array_create(3);

section_inst_list[0] = ds_list_create(); // Lists of all body section insts so we can destroy them in order from last to first
section_inst_list[1] = ds_list_create();
section_inst_list[2] = ds_list_create();

destroyed[0] = false;
destroyed[1] = false;
destroyed[2] = false;
destroy_init[0] = false;
destroy_init[1] = false;
destroy_init[2] = false;
boss_count = 3;

boss_destroyed = false;
heart_spawn_x = 0;
heart_spawn_y = 0;
heart_spawned = false;
heart_collected = false;

section_destroy_delay = 16;

flash_frame = 0;

init = true;
