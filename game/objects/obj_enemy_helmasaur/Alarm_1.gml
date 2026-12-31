/// @description obj_enemy_helmasaur Alarm 1 Event - Update Facing sprites

dir = dir_face_angle(angle);
enemy_update_sprite(state);

alarm[1] = irandom_range(update_facing_sprite_delay_min, update_facing_sprite_delay_max);
