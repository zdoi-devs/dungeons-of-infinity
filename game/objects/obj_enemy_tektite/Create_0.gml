/// @description obj_enemy_tektite Create Event - Tektite, which jumps around

event_inherited();

size = ENEMY_SIZE.LARGE;

gravity_amount = -0.075;

jump_z = 2;
travel_speed = 1.2;

wall_collide_bounce = true;

hops = 0;

walking_layer = layer;

check_for_water = true;

enemy_update_state(choose(ENEMY_STATE.STANDING, ENEMY_STATE.JUMPING));
