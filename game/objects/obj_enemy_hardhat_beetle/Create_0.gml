/// @description obj_enemy_hardhat_beetle Create Event - Hardhat Beetle, which pushes Link away

event_inherited();

size = ENEMY_SIZE.MEDIUM;

travel_speed = 0.5;

check_for_water = true;
in_water_spr_w = sprite_width + 4;

// Whether it moves like in A Link to the Past. Changing the option only affects the next ones that appear
is_alttp = global.alttp_hardhat_beetles;
if (is_alttp) {
  enemy_slide_start();
  obj_set_image_speed(HARDHAT_BEETLE_IMAGE_SPEED);
}

enemy_update_state(ENEMY_STATE.WALKING);
