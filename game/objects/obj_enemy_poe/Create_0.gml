/// @description obj_enemy_poe Create Event - Poe, a ghost that floats through walls

event_inherited();

size = ENEMY_SIZE.SMALL;

switch (global.level.Index) {
  case DUNGEON_LEVEL.CATACOMBS:
    image_index = 1;
    attack = 1;
    break;

  default:
    image_index = 0;
    attack = 1.5;
    enemy_set_energy(3);
    break;

  case DUNGEON_LEVEL.AGHANIM1:
    sprite_index = spr_enemy_floating_head;
    attack = 2.0;
    enemy_set_energy(6);
    break;
}

ignore_walls = true;

dir = 1;

z = 12;
obj_set_y(y_base);

room_factor_w = global.level.Rooms[room_index].GridW == 2 ? 2 : 1;
room_factor_h = global.level.Rooms[room_index].GridH == 2 ? 3 : 1;

cycle_t = 0;
t_inc = 0.008;

t_dir = choose(1, -1);
frames = round((2 * pi) / t_inc); // Frames for a full revolution

enemy_update_state(ENEMY_STATE.WALKING);

layer = global.layer_id_objs_highest;

is_poe = (sprite_index == spr_enemy_poe);
light_index = lighting_create_light(room_index, x, y, 0.8, [0.5, 0.45, 0.4]);
lighting_update_light_visible(room_index, light_index, is_poe);

setup = true;
