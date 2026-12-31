/// @description obj_ice_shard Create Event - Shard of broken ice

obj_set_y(y);

floor_level_str = get_floor_level_string(floor_level);

vz = 3.5;
g = -0.2;
var _angle = irandom(45) * 8;
var _speed = random_range(0.2, 0.7);
vx = lengthdir_x(_speed, _angle);
vy = lengthdir_y(_speed, _angle);
sprite_index = choose(spr_ice_shard_s, spr_ice_shard_s, spr_ice_shard_s, spr_ice_shard_m, spr_ice_shard_m, spr_ice_shard_l);
