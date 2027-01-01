/// @description obj_boss_armos Create Event - One of the Armos Knights

event_inherited();

enemy_update_state(ENEMY_STATE.IDLE);

image_speed = 0;

room_x = global.level.Rooms[room_index].x;
room_y = global.level.Rooms[room_index].y;

destroy_obj = obj_boss_armos_explosion;
hit_sound = SND_BOSS_HIT;
destroy_sound = SND_BOSS_DESTROY;

circle_angle_start = 0;
circle_angle = 0;

waypoint_x = 0;
waypoint_y = 0;

knock_back_time_len = 20;
knock_back_v = 4.0;

is_in_place = false; // It reached its place in the ALttP formation, and moves along with it

init = true;
