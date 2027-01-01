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

// Whether it behaves like in A Link to the Past. Changing the option only affects the next ones that appear
is_alttp = global.alttp_mini_moldorms;
if (is_alttp)
  mini_moldorm_init_alttp();
else
  alarm[0] = irandom_range(20, 40);
