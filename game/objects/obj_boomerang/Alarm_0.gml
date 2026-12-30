/// @description obj_boomerang Alarm 0 Event - Wall Collide Delay

vx *= -0.75;
vy *= -0.75;

instance_create_layer(x, y, "EffectsProjectiles_" + get_floor_level_string(obj_link.floor_level), obj_wall_hit);
