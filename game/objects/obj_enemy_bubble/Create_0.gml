/// @description obj_enemy_bubble Create Event - Bubble that takes Link's magic

event_inherited();

size = ENEMY_SIZE.TINY;

bubble_angle[0] = 0;
bubble_angle[1] = 90;
bubble_angle[2] = 180;
bubble_angle[3] = 270;

// What is like in A Link to the Past. Changing the logic option only affects the next ones that appear, while
// alttp_enemies_update_visuals() keeps the other one up to date
alttp_visuals = global.alttp_enemies[ALTTP_ENEMY.BUBBLES].visuals;
spark_frame = 0;

Type = (global.level.Index >= DUNGEON_LEVEL.MOLDORMS_LAIR ? 1 : 0);

switch (Type) {
  case 0:
    attack = 1.25;
    travel_speed = 1;
    break;
  case 1:
    attack = 2.25;
    travel_speed = 1.25;
    break;
}

vx = choose(-travel_speed, travel_speed);
vy = choose(-travel_speed, travel_speed);

wall_collide_bounce = true;

light_index = lighting_create_light(room_index, x, y, 0.7, [0.9, 0.1, 0.1]);

enemy_update_state(ENEMY_STATE.WALKING);
