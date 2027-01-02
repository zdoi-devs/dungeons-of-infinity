/// @description obj_projectile Create Event - Parent of all projectiles

enemy = false;

room_index = dungeon_get_room_index(x, y);

wall_collide_delay = false;
wall_collided = false;

Level = 0;

Index = 0; // Some projectile classes have different types, use index to distinguish

damage = 1;
hit_v = 1.25;
hit_time = 12;

if (!variable_instance_exists(id, "floor_level"))
  floor_level = get_floor_level_id(x, y);
floor_level_str = get_floor_level_string(floor_level);

outside_room_destroy = true;
outside_camera_destroy = false;
outside_destroyed = false;

hit_crystal_switch = false;

link_touch_destroy = true;

light_index = -1;

last_image_speed = 1;

vx = 0;
vy = 0;
z = 0;
obj_set_y(y);
