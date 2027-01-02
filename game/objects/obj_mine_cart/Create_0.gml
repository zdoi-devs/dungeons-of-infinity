/// @description obj_mine_cart Create Event - Mine cart moving through the mines

floor_level = get_floor_level_id(x, y);

dwarf_sprite = spr_mine_cart_dwarf_right;
rock_sprite = spr_mine_rocks_h;
rock_dir_x = 1;

rock_index = irandom(8);

vx = 0;
vy = 0;
travel_speed = 0.5;

dir_switch_inst = noone;
dir_switch = false;
dir_switch_next_dir = 0;

last_image_speed = image_speed;
