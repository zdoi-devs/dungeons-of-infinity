/// @description obj_enemy_keese Create Event - Keese, a bat

event_inherited();

size = ENEMY_SIZE.TINY;

Type = (global.level.Index > DUNGEON_LEVEL.RUINS ? 1 : 0);

switch (Type) {
  case 0:
    attack = 0.25;
    break;

  case 1:
    attack = 1.5;
    break;
}

ignore_walls = true;
contain_in_room = true;
travel_speed = 1;
angle_dir = 0;
max_z = 20;
land = false;

// What is like in A Link to the Past. Changing the logic option only affects the next ones that appear, while
// alttp_enemies_update_visuals() keeps the other one up to date
alttp_visuals = global.alttp_enemies[ALTTP_ENEMY.KEESE].visuals;
alttp_logic = global.alttp_enemies[ALTTP_ENEMY.KEESE].logic;
angle = 0;
turn_dir = 1;
flight_frames = 0; // Frames until it lands
if (alttp_visuals)
  obj_set_image_speed(KEESE_IMAGE_SPEED);

enemy_update_state(ENEMY_STATE.STANDING); // can_fly is set to false in Standing state, but set it back to true right after so first encounter with Link he flies away
can_fly = true;

check_for_water = true;
in_water_spr_w = sprite_width - 2;
in_water_spr_y_offset = -2;
