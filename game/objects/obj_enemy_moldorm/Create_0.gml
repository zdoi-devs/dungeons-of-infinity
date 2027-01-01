/// @description obj_enemy_moldorm Create Event - Small Moldorm

event_inherited();

size = ENEMY_SIZE.MEDIUM;

wall_collide_bounce = true;

dir = irandom(360);
dir_v = 0;

travel_speed = 1.5;

old_x = x;
old_y = y;

body_x = x;
body_y = y;

tail_x = x;
tail_y = y;

enemy_update_state(ENEMY_STATE.WALKING);

// What is like in A Link to the Past. Changing the logic option only affects the next ones that appear, while
// alttp_enemies_update_visuals() keeps the other one up to date
alttp_visuals = global.alttp_enemies[ALTTP_ENEMY.MINI_MOLDORMS].visuals;
alttp_logic = global.alttp_enemies[ALTTP_ENEMY.MINI_MOLDORMS].logic;
mini_moldorm_init_alttp();
if (!alttp_logic)
  alarm[0] = irandom_range(20, 40);
