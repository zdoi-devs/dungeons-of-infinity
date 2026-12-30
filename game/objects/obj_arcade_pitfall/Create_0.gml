/// @description obj_arcade_pitfall Create Event - Pitfall arcade game

event_inherited();

cam_w = 160;
cam_h = 140;

room_w = 488;
room_h = cam_h;

cam_x = 0;
cam_x_min = cam_x;
cam_x_max = room_w - cam_w;
cam_dir = 1;

cam_w_2 = cam_w / 2;
cam_h_2 = cam_h / 2;
cam_w_3 = cam_w / 3;
cam_h_3 = cam_h / 3;
cam_w_4 = cam_w / 4;
cam_h_4 = cam_h / 4;

harry = noone;
harry_start_x = cam_x + 32;
harry_start_y = 112;

music = snd_pitfall_music1;

next_enemy = choose(obj_pitfall_scorpion, obj_pitfall_bat);
next_enemy_spawn_x = cam_x + cam_w_2;

score_points = 0;
hiscore = arcade_hiscore_load(ARCADE_GAME.PITFALL);
if (hiscore == -1)
  hiscore = 5000;

show_new_hiscore = false;
