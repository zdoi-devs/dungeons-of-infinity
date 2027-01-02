/// @description obj_enemy_chicken Create Event - Chicken that strikes back when it is hit

event_inherited();

normal_layer = layer;
pickup_layer = ((floor_level == UPPER || floor_level == UPPER_LOWER) ? global.layer_id_objs_higher_upper : global.layer_id_objs_higher_lower);

travel_speed = 0.75;
run_speed = 1.25;
speed_throw = 4;
jump_speed = 1.5;
can_hurt_link = false;

egg = chance_roll(CHANCE_CHICKEN_EGG) && !global.challenges[CHALLENGES.NO_FOOD];
golden_egg = (egg ? chance_roll(CHANCE_CHICKEN_GOLDEN_EGG) : false);

obj_set_image_speed(0.5);

wall_collide_bounce = true;
contain_in_room = true;
contain_in_room_bounce = false;
hit_sound = SND_CHICKEN_HIT;
hops = 0;

picked_up = false;
scared = false;

save_variables = ["egg"];

enemy_update_state(ENEMY_STATE.WALKING);
