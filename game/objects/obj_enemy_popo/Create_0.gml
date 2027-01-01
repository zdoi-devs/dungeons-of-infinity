/// @description obj_enemy_popo Create Event - Popo, a creature with tentacles

event_inherited(); // parent: obj_enemy

size = ENEMY_SIZE.SMALL;

// What is like in A Link to the Past. Changing the logic option only affects the next ones that appear, while
// alttp_enemies_update_visuals() keeps the other one up to date
alttp_visuals = global.alttp_enemies[ALTTP_ENEMY.POPOS].visuals;
alttp_logic = global.alttp_enemies[ALTTP_ENEMY.POPOS].logic;
popo_step = POPO_STEP.REST;
popo_frames = 0; // Frames left until the next step
angle = 0; // Where it moves to, from 0 to 15
jerk_delay = choose(POPO_JERK_DELAY, POPO_JERK_DELAY_SLOW); // The original has as many slow ones as fast ones
image_frame = 0;
image_step = 0; // Index in the animation tables

if (alttp_visuals) {
  obj_set_image_speed(0);
} else {
  obj_set_image_speed(choose(1, 0.5));
  alarm[0] = irandom_range(90, 180);
}

max_speed = 0.4;
move_delay = 10;

check_for_water = true;
in_water_spr_w = sprite_width + 2;
in_water_spr_y_offset = -4;

enemy_update_state(alttp_logic ? ENEMY_STATE.WALKING : choose(ENEMY_STATE.STANDING, ENEMY_STATE.WALKING));

wall_collide_bounce = true;

shadow_offset_y = -1;

vxold = vx;
vyold = vy;
