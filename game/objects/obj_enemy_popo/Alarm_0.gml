/// @description obj_enemy_popo Alarm 0 Event - Wiggle speed switch

obj_set_image_speed(image_speed == 1 ? 0.5 : 1);

alarm[0] = irandom_range(90, 180);
