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

// What is like in A Link to the Past. Changing the logic option only affects the next ones that appear, while
// alttp_enemies_update_visuals() keeps the other one up to date
alttp_visuals = global.alttp_enemies[ALTTP_ENEMY.HELMASAURS].visuals;
alttp_logic = global.alttp_enemies[ALTTP_ENEMY.HELMASAURS].logic;
if (alttp_visuals)
  obj_set_image_speed(HELMASAUR_IMAGE_SPEED);
if (alttp_logic) {
  dir = DIR_RIGHT;
  enemy_slide_start();
  enemy_update_state(ENEMY_STATE.WALKING);
} else {
  alarm[2] = irandom_range(15, 60);
  enemy_update_state(ENEMY_STATE.STANDING);
  helmasaur_update_dir();
}
