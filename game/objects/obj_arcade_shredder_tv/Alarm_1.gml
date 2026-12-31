/// @description obj_arcade_shredder_tv Alarm 1 Event - animation frame

animation_index = (animation_index + 1) mod 12;
animation_frame_face = animation_index div 2;
animation_frame_mask = animation_index mod 2;
alarm[1] = animation_delay;
