/// @description obj_hookshot Create Event - Hookshot while it is flying

event_inherited();

travel_speed = 4;
dir = 0;
dist_from_link = 8;
dist_max = 110;
returning = false;
b_box_edge = 0;
start_point_x = x;
start_point_y = y;

chains = 0;
chain_x_list = ds_list_create();
chain_y_list = ds_list_create();
chain_ani_counter = 3;
chain_ani_frame = 0;

floor_level = obj_link.floor_level;
floor_level_str = get_floor_level_string(floor_level);

hit_enemy = false;

fly_frames = 0;

// "Hookshot Pulls Link". Changing the option only affects the next shot
can_pull = global.hookshot_pull || cheat_on("Cheat_Hookshot_Anything");
is_pulling = false;
pull_distance = 0; // Pixels that are left
pulled_distance = 0;

going_through_bushes = false;

captured_item = noone;
captured_item_center_x = 0;
captured_item_center_y = 0;
switch (obj_link.facing) {
  case DIR_UP:
    dir = 90;
    obj_set_y(y_base - 4);
    b_box_edge = obj_link.bbox_top;
    x -= 4;
    start_point_x -= 4;
    start_point_y = b_box_edge - 3;
    break;
  case DIR_DOWN:
    dir = 270;
    obj_set_y(y_base + 4);
    b_box_edge = obj_link.bbox_bottom;
    x += 4;
    start_point_x += 4;
    start_point_y = b_box_edge + 5;
    break;
  case DIR_LEFT:
    dir = 180;
    x -= 4;
    b_box_edge = obj_link.bbox_left;
    start_point_x = b_box_edge - 3;
    break;
  case DIR_RIGHT:
    dir = 0;
    x += 4;
    b_box_edge = obj_link.bbox_right;
    start_point_x = b_box_edge + 4;
    break;
}

vx = lengthdir_x(travel_speed, dir);
vy = lengthdir_y(travel_speed, dir);

image_angle = dir;

sound_inst = sound_play(SND_HOOKSHOT, true);
sound_paused = false;

outside_room_destroy = false;

// Whether it works like in A Link to the Past. Changing the option only affects the next shot
is_alttp = global.alttp_hookshot;
if (is_alttp)
  hookshot_start_alttp();
