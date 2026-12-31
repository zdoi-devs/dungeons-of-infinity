/// @description obj_bomb_explosion Create Event - Explosion of a bomb, including its damage

// Feather disable GM2064
event_inherited();

collision_list = ds_list_create();

exploded_curtains = false;
exploded_doors = false;

blast_radius_doors = 16;
blast_radius_link = 24;
blast_radius_enemies = (global.level.Index == DUNGEON_LEVEL.AGHANIM2 ? 24 : 32); // Small radius for Aghanim bombs
blast_radius_pickup_objs = 32;

max_damage = 2;

last_image_speed = 1;

explosion_light_inst = instance_create_layer(x, y, layer, obj_explosion_light, { floor_level: floor_level });

audio_play_sound(snd_bomb_blow, 1, false);
