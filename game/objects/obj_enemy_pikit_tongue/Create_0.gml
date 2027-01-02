/// @description obj_enemy_pikit_tongue Create Event - Tongue of a Pikit

last_image_speed = image_speed;
start_x = x;
start_y = y;
offset_x = 0;
offset_y = 0;
dist = 0;
max_dist = 30;
grab_dist = 20;
angle = 0;
inc = 6;
inc_delay = 4;
dir = 1; // 1 = extending, -1 = retracting
parent_inst = noone;
state = 0;
knock_back_color_frame = 0;
item_grabbed = false;
item_inst = noone;
hit = false;
alarm[0] = inc_delay;
