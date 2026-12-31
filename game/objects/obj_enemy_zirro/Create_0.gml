/// @description obj_enemy_zirro Create Event - Zirro, which drops bombs

event_inherited();

ignore_walls = true;
contain_in_room = true;
travel_speed = 0.75;

zs = 16;
z = zs;
zt = 0;
obj_set_y(y_base);

layer = global.layer_id_objs_highest;

enemy_update_state(ENEMY_STATE.WALKING);
