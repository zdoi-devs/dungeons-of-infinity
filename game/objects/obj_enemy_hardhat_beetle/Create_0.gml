/// @description obj_enemy_hardhat_beetle Create Event - Hardhat Beetle, which pushes Link away

event_inherited();

size = ENEMY_SIZE.MEDIUM;

travel_speed = 0.5;

check_for_water = true;
in_water_spr_w = sprite_width + 4;

// What is like in A Link to the Past. Changing the logic option only affects the next ones that appear, while
// alttp_enemies_update_visuals() keeps the other one up to date
alttp_visuals = global.alttp_enemies[ALTTP_ENEMY.HARDHAT_BEETLES].visuals;
alttp_logic = global.alttp_enemies[ALTTP_ENEMY.HARDHAT_BEETLES].logic;
if (alttp_visuals)
  obj_set_image_speed(HARDHAT_BEETLE_IMAGE_SPEED);
if (alttp_logic)
  enemy_slide_start();

enemy_update_state(ENEMY_STATE.WALKING);
