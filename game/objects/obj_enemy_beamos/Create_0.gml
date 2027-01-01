/// @description obj_enemy_beamos Create Event - Beamos statue with a rotating laser eye

event_inherited();

switch (global.level.Index) {
  default:
    Index = 0;
    attack = 2;
    break;

  case DUNGEON_LEVEL.WATER_TEMPLE:
    Index = 1;
    attack = 2.75;
    break;

  case DUNGEON_LEVEL.AGHANIM1:
    Index = 2;
    attack = 3.5;
    break;
}

floor_level_str = get_floor_level_string(x, y);
wall_inst = noone;

// What is like in A Link to the Past. Changing the logic option only affects the next ones that appear, while
// alttp_enemies_update_visuals() keeps the other one up to date
alttp_visuals = global.alttp_enemies[ALTTP_ENEMY.BEAMOS].visuals;
alttp_logic = global.alttp_enemies[ALTTP_ENEMY.BEAMOS].logic;

eye_r = 5;
eye_a = (alttp_logic ? 180 : 0);
eye_img_index = 0;
eye_scale_x = 1;
beamos_update_eye_image();
eye_x = beamos_eye_x();
eye_y = beamos_eye_y();
eye_move = true;
eye_move_delay = 4;
eye_light = lighting_create_light(room_index, eye_x, eye_y, 0.18, [0.6, 0.6, 0.6]);

angle_to_link = 0;
sight_distance = 140;

beamos_laser_reset();
laser_point_spacing = 3;
laser_lights = [];
light_array_index = array_create(3, -1);

laser_length = 25;

flashing = false;
flash_colors = [KNOCKBACK_RED, KNOCKBACK_BLUE, KNOCKBACK_RED, KNOCKBACK_GREEN, KNOCKBACK_RED, KNOCKBACK_BLUE, KNOCKBACK_RED];
flash_color_index = 0;
flash_speed = 2;

can_shoot = false;
can_shoot_delay = 16;
shooting = false;

wall_init = true;

alarm[0] = eye_move_delay;
alarm[1] = can_shoot_delay;

closest_wall = 0;
closest_wall_pos_x = 0;
closest_wall_pos_y = 0;

check_for_water = true;
