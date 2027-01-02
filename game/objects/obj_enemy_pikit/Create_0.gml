/// @description obj_enemy_pikit Create Event - Pikit, which steals items with its tongue

event_inherited();

size = ENEMY_SIZE.SMALL;

gravity_amount = -0.1;

check_for_water = true;
in_water_spr_w = sprite_width + 2;

speed1 = 0.75;
speed2 = 1;
speed3 = 1.25;
jump_speed = 1.5;
stand_pause = 30;
shoot = false;
can_shoot = true;
can_shoot_pause = 45;
tongue_inst = noone;
swallowed_item_class = -1;
swallowed_item_index = -1;
swallowed_item_amount = 0;

save_variables = ["swallowed_item_class", "swallowed_item_index", "swallowed_item_amount"];

wall_collide_bounce = true;

enemy_update_state(choose(ENEMY_STATE.STANDING, ENEMY_STATE.JUMPING));
