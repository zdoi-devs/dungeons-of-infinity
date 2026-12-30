/// @description obj_door Create Event - Door between two rooms

Status = DOOR_STATUS.OPEN;
room_index = 0;
Location = "";
Position = -1;
floor_level = UPPER;
linked_door = noone;
curtain_inst = noone;
entrance = false;
exits_level = false;
ConnectedRoomIndex = 0;
secret_type = -1;

open = false;
close = false;
unlock = false;

add_tracks = false; // For mine level

door_change_ani_frame = 0;

lighting_frame = 0;

floor_light = -1;
entrance_light = -1;

passage_area = array_create(4, 0); // This will hold the 4 coordinates of the passageway between doors for light dimming.

wall_inst = noone; // Wall if door is locked or closed

update_status = true;
