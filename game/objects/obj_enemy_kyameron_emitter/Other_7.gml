/// @description obj_enemy_kyameron_emitter Animation End Event

// Feather disable GM2064
switch (state) {
  case ENEMY_STATE.JUMPING:
    enemy_update_state(ENEMY_STATE.IDLE);
    var _moving_inst = instance_create_layer(x, y, layer, obj_enemy_kyameron_moving, { room_index: room_index, floor_level: floor_level, item_holding: -1 });
    _moving_inst.parent_inst = self;
    _moving_inst.alarm[0] = moving_time;
    break;
}
