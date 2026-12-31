/// @description obj_pickup_obj Create Event - Parent of everything Link can lift and throw

state = PICKUP_OBJ_STATE.IDLE;

travel_speed = 2.5;
g = -0.125;
vx = 0;
vy = 0;
vz = 0;
vz_init = 1.5;
z = 0;
obj_set_y(y);

wall_collided = false;
wall_bounce_factor = 0.25;
check_wall_collide = true;

bounces = 2;
destroy_on_contact = false;
destroyed_by_sword = false;
destroyed_by_projectile = false;
destroyed_by_exit_room = false;

hit_crystal_switch = false;

wall_obj = noone;
contents_obj = -1;
contents_obj_x = x;
contents_obj_y = y;

draw_shadow = false;
shadow_at_rest = true;

hidden = false;

Index = 0;

if (!variable_instance_exists(id, "floor_level"))
  floor_level = get_floor_level_id(x, y_base);
floor_level_str = get_floor_level_string(floor_level);

room_index = dungeon_get_room_index(x, y_base);
light_index = -1;
Lighting = true;

in_water = false;
in_water_spr_w = 16;
in_water_spr_x_offset = 0;
in_water_spr_y_offset = -4;

alarm[11] = 2;

mask_index = sprite_index;
