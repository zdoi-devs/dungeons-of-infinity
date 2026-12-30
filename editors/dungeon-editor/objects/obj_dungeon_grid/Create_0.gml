/// @description obj_dungeon_grid Create Event - Grid of rooms on the right and all buttons around it

room_buttons = array_create(0);
room_set_grid_w = 1;
room_set_grid_h = 1;

global.room_button_w = 64;

global.dungeon_class = DUNGEON_CLASS.CASTLE;
global.dungeon_index = 0;

for (var _grid_y = 0; _grid_y < DUNGEON_GRID_MAX; _grid_y++) {
  for (var _grid_x = 0; _grid_x < DUNGEON_GRID_MAX; _grid_x++) {
    room_button_create(-1, _grid_x, _grid_y, 1, 1);
  }
}

original_cam_w = camera_get_view_width(view_camera[1]);
original_cam_h = camera_get_view_height(view_camera[1]);
cam_ratio = original_cam_w / original_cam_h;

cam_current_w = original_cam_w;
cam_current_h = original_cam_h;

update_zoom = false;

panning = false;
win_move_mx = 0;
win_move_my = 0;
win_move_pos_x = 0;
win_move_pos_y = 0;

door_status_colors = array_create(5);
door_status_colors[DOOR_STATUS.OPEN] = c_black;
door_status_colors[DOOR_STATUS.CLOSED] = c_maroon;
door_status_colors[DOOR_STATUS.LOCKED] = c_yellow;
door_status_colors[DOOR_STATUS.ENTRANCE] = c_white;
door_status_colors[DOOR_STATUS.EXIT] = c_blue;

dungeon_grid_init_button_positions();

dungeon_grid_create_dungeon_buttons();

dungeon_grid_create_special_object_buttons();

dungeon_grid_create_section_buttons();

switch_block_colors = array_create(3);
switch_block_colors[0] = c_orange;
switch_block_colors[1] = c_blue;
switch_block_colors[2] = c_green;

dungeon_grid_create_warp_and_shift_buttons();

msg_box_dungeon_del = noone;
