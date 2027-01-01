/// @description obj_enemy_helmasaur Create Event - Helmasaur, which is protected by its mask

event_inherited();

size = ENEMY_SIZE.SMALL;

travel_speed = 1;
angle = 0;
charge_angle = 0;
rotate_speed = 3;
change_dir_delay_min = 10;
change_dir_delay_max = 40;
pushback_time_len = 15;

update_facing_sprite_delay_min = 5;
update_facing_sprite_delay_max = 10;

// Whether it moves like in A Link to the Past. Changing the option only affects the next ones that appear
is_alttp = global.alttp_helmasaurs;
if (is_alttp) {
  dir = DIR_RIGHT;
  enemy_slide_start();
  obj_set_image_speed(HELMASAUR_IMAGE_SPEED);
  enemy_update_state(ENEMY_STATE.WALKING);
} else {
  alarm[2] = irandom_range(15, 60);
  enemy_update_state(ENEMY_STATE.STANDING);
  helmasaur_update_dir();
}
