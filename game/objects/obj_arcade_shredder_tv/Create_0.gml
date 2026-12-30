/// @description obj_arcade_shredder_tv Create Event - Shredder TV arcade game

event_inherited();

instance_destroy(wall_inst);

wall_inst = wall_obj_create("ObjsHigher_" + floor_level_str, bbox_left, bbox_top, 3.75, 2);
wall_inst.floor_level = floor_level;

mini_screen_y = y - 25;
cam_w = 128;
cam_h = 112;

room_w = cam_w;
room_h = cam_h;

cam_w_2 = cam_w / 2;
cam_h_2 = cam_h / 2;
cam_w_3 = cam_w / 3;
cam_h_3 = cam_h / 3;
cam_w_4 = cam_w / 4;
cam_h_4 = cam_h / 4;

mini_screen_sprite = spr_arcade_screen_shredder_tv;

animation_index = 0;
animation_frame_face = 0;
animation_frame_mask = 0;
animation_delay = 20;
alarm[1] = animation_delay;
