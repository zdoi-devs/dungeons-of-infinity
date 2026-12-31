/// @description obj_item_gem Create Event - Gem

event_inherited();

shadow_offset_x = 0.5;
shadow_offset_y = -1;

shimmer = false;
shimmer_frame = 0;
shimmer_delay = 30;
shimmer_frame_delay = 5;
alarm[1] = 1;

can_pickup = true;

in_water_spr_x_offset = 0.5;
in_water_spr_y_offset = -5;

item_set_index(gem_pick_index());
