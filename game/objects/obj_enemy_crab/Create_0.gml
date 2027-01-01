/// @description obj_enemy_crab Create Event - Crab that runs sideways

event_inherited();

size = ENEMY_SIZE.MEDIUM;

travel_speed = 0.5;
wall_collide_bounce = true;

check_for_water = true;
in_water_spr_w = sprite_width - 4;

// What is like in A Link to the Past. Changing the logic option only affects the next ones that appear, while
// alttp_enemies_update_visuals() keeps the other one up to date
alttp_visuals = global.alttp_enemies[ALTTP_ENEMY.CRABS].visuals;
alttp_logic = global.alttp_enemies[ALTTP_ENEMY.CRABS].logic;
frame = 0;
move_frames = 0; // Frames left until it picks another direction
if (alttp_visuals)
  obj_set_image_speed(0);

enemy_update_state(ENEMY_STATE.WALKING);
