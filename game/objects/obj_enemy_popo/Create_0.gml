/// @description obj_enemy_popo Create Event - Popo, a creature with tentacles

event_inherited(); // parent: obj_enemy

size = ENEMY_SIZE.SMALL;

obj_set_image_speed(choose(1, 0.5));
alarm[0] = irandom_range(90, 180);

max_speed = 0.4;
move_delay = 10;

check_for_water = true;
in_water_spr_w = sprite_width + 2;
in_water_spr_y_offset = -4;

enemy_update_state(choose(ENEMY_STATE.STANDING, ENEMY_STATE.WALKING));

wall_collide_bounce = true;

shadow_offset_y = -1;

vxold = vx;
vyold = vy;
