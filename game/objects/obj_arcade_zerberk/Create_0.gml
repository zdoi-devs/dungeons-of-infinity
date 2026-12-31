/// @description obj_arcade_zerberk Create Event - Zerberk arcade game

event_inherited();

cam_w = 192;
cam_h = 168;
cam_x = 0;
cam_y = 0;
room_w = cam_w;
room_h = cam_h;

cam_w_2 = cam_w / 2;
cam_h_2 = cam_h / 2;
cam_w_3 = cam_w / 3;
cam_h_3 = cam_h / 3;
cam_w_4 = cam_w / 4;
cam_h_4 = cam_h / 4;

hero = noone;

Level = 0;
lives_left = 2;
score_points = 0;

hiscore = arcade_hiscore_load(ARCADE_GAME.ZERBERK);
if (hiscore == -1)
  hiscore = 3000;

level_corners_x = [4, 60, 128, 184];
level_corners_y = [4, 48, 108, 152];

wall_width = [60, 72, 60];
wall_height = [48, 64, 48];

next_door_start = 6;
door_start = 0;
door_end = 0;

start_wall_data = 0;
end_wall_data = 0;

spawned_arcade = false;
spawn_arcade_score = 2000;
