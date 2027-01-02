/// @description obj_enemy_buzz_blob Create Event - Buzz Blob, which shocks Link if he uses his sword

event_inherited();

size = ENEMY_SIZE.SMALL;

enemy_update_state(ENEMY_STATE.WALKING);

travel_speed = 0.15;
buzz_blob_update_dir();

check_for_water = true;
in_water_spr_w = sprite_width + 2;

wall_collide_bounce = true;

shock_pal = 0;

light_index = lighting_create_light(room_index, x, y, 0.8, [0.5, 0.5, 0.5], false);
