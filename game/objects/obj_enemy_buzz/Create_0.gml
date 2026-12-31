/// @description obj_enemy_buzz Create Event - Buzz, which hops around and bounces off walls

// Mask shouldn't be full image, it was 16x16, but in some rare cases buzz could slip through walls when in 16 wide cracks next to monuments.
// Setting the mask to 14x14 solved this. Not sure what the issue is, something with collision

event_inherited();

size = ENEMY_SIZE.TINY;

gravity_amount = -0.2;

walk_speed = 1.5;
jump_speed = 2.25;
travel_speed = 0;

check_for_water = true;
in_water_spr_y_offset = 1;

wall_collide_bounce = true;

hops = 0;
dir = random_dir();
enemy_update_state(choose(ENEMY_STATE.STANDING, ENEMY_STATE.STANDING, ENEMY_STATE.WALKING));
