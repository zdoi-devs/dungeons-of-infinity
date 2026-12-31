/// @description obj_enemy_guru Create Event - Fireball of a Guru bar

event_inherited();

layer = global.layer_id_objs_highest;
visible = true;

Type = gurus_get_type();

switch (Type) {
  case 0:
    attack = 1.5;
    light_index = lighting_create_light(room_index, x, y, 0.6, [0.7, 0.3, 0.1]);
    break;
  case 1:
    attack = 2.5;
    light_index = lighting_create_light(room_index, x, y, 0.6, [0.1, 0.3, 0.7]);
    break;
  case 2:
    attack = 3.25;
    light_index = lighting_create_light(room_index, x, y, 0.6, [0.7, 0.1, 0.1]);
    break;
}

state = ENEMY_STATE.WALKING;
enemy_update_state(ENEMY_STATE.WALKING);
