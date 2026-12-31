/// @description obj_enemy_armos Create Event - Armos statue that comes alive near Link

event_inherited();

size = ENEMY_SIZE.LARGE;

travel_speed = 0.75;
jump_vz = 2;
gravity_amount = -0.2;
gravity_status = true;

wake_colors = array_create(0);
array_insert(wake_colors, 0, KNOCKBACK_RED, KNOCKBACK_GREEN, KNOCKBACK_BLUE);
wake_color_frame = 0;

check_for_water = true;
in_water_spr_w = sprite_width + 4;

enemy_update_state(ENEMY_STATE.IDLE);
