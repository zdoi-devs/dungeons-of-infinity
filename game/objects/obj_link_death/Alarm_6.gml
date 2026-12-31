/// @description obj_link_death Alarm 6 Event - Lights around Link

revive_link = true;
obj_link.star_color_index = 0;
instance_create_depth(obj_link.x + 4, obj_link.y - 5, depth - 10, obj_link_revive);
alarm[7] = 90;
