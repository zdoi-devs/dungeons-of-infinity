/// @description obj_main Create Event - Loads the dungeon data and creates the editor

// The compiler fills in the path of this project, so the file is found wherever the repository is stored
#macro TEMPLATESFILE (filename_path(GM_project_filename) + "../../game/datafiles/data/data_d")

data_init_door_coordinates();

global.section_obj_coordinates = json_parse(buffer_read(buffer_load("SectionObjCoordinates.json"), buffer_string));

global.dungeon_grid_x = 360;
global.dungeon_grid_y = 90;
global.dungeon_grid_x_2 = global.dungeon_grid_x / 2;
global.dungeon_grid_y_2 = global.dungeon_grid_y / 2;
global.dungeon_grid_w = 512;
global.dungeon_grid_h = 512;
view_xport[1] = global.dungeon_grid_x;
view_yport[1] = global.dungeon_grid_y;

global.dungeon_room_x = 480;
global.dungeon_room_y = 24;

instance_create_layer(0, camera_get_view_y(view_camera[1]), "UI", obj_dungeon_grid);

instance_create_layer(global.dungeon_room_x, global.dungeon_room_y, "UI", obj_dungeon_room);

global.data_dungeons = json_parse(buffer_read(buffer_load(TEMPLATESFILE), buffer_string));

//			//	}
//			//}

global.dungeon_class = DUNGEON_CLASS.CASTLE;
global.dungeon_index = 0;
global.active_room = 0;
room_buttons_load_from_dungeon();

pal_swap_init_system(shd_pal_swapper, noone, noone);

fps_shown = 0;
fps_update_counter = 0;
fps_updates = 0;
fps_average_addition = 0;
fps_average = 0;

global.msg_box_flag = false;

msg_box_quit = noone;

// Quick tests for the keys F1 to F4. Replace undefined with a function to use a key, see docs/LEVEL_EDITORS.md
test_actions = [];
test_actions[0] = undefined; // F1
test_actions[1] = undefined; // F2
test_actions[2] = undefined; // F3
test_actions[3] = undefined; // F4

