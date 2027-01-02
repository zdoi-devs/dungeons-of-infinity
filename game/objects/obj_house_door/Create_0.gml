/// @description obj_house_door Create Event - Door of a house in the village

floor_level = get_floor_level_id(x, y);
Location = "Top";
passage_orientation = TOP_BOTTOM;

passage_area = array_create(4, 0); // This will hold the 4 coordinates of the passageway
passage_area[0] = x - 4;
passage_area[1] = y - 40;
passage_area[2] = x + 20;
passage_area[3] = y - 2;

house_room_index = 0; // Which Room index the door will take you to
house_x = 0;
house_y = 0;

wall_inst = wall_obj_create("Objs_" + get_floor_level_string(floor_level), x, y, 2, 2);
wall_inst.floor_level = floor_level;
wall_inst.block_link = false;
