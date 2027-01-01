/// @description obj_enemy_hoarder Create Event - Hoarder, which hides under a bush

event_inherited();

size = ENEMY_SIZE.TINY;

normal_speed = 0.8;
angry_speed = normal_speed + 0.25;
travel_speed = normal_speed;
angle = irandom(360);
charge_angle = angle;
rotate_speed = 5;
change_dir_delay_min = 10;
change_dir_delay_max = 30;

// What is like in A Link to the Past. Changing the logic option only affects the next ones that appear, while
// alttp_enemies_update_visuals() keeps the other one up to date
alttp_visuals = global.alttp_enemies[ALTTP_ENEMY.HOARDERS].visuals;
alttp_logic = global.alttp_enemies[ALTTP_ENEMY.HOARDERS].logic;
if (alttp_visuals)
  obj_set_image_speed(HOARDER_IMAGE_SPEED);
if (alttp_logic) {
  frame = irandom(HOARDER_TURN_DELAY - 1);
  wall_time = 0;
  flee_vx = 0;
  flee_vy = 0;
}

enemy_update_state(ENEMY_STATE.WALKING);
