/// @description obj_castle_wall_door Create Event - Door in the outer castle wall

floor_level = get_floor_level_id(x, y);

passage_area = array_create(4, 0); // This will hold the 4 coordinates of the passageway
passage_area[0] = x;
passage_area[1] = y - 64;
passage_area[2] = x + 32;
passage_area[3] = y + 8;
passage_orientation = TOP_BOTTOM;

closed = true;
opened = false;
