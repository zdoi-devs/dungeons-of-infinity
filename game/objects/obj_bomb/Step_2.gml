/// @description obj_bomb End Step Event

// Feather disable GM2064
switch (state) {
  case PICKUP_OBJ_STATE.PICKED_UP:
    if (!red) {
      alarm[0] = -1;
      alarm[1] = -1;
      obj_set_image_speed(0);
      image_index = 0;
    }
    break;

  case PICKUP_OBJ_STATE.DESTROYED:
    break;
}

if (blow_up) {
  var _inst = instance_create_layer(obj_center_x(), obj_center_y(), "ObjsHigher_" + floor_level_str, obj_bomb_explosion, { floor_level: floor_level });
  if (red) {
    _inst.max_damage = 4;
  }

  if (obj_link.item_holding == id) {
    with (obj_link) {
      item_holding = noone;
      link_update_state(LINK_STATE.STANDING);
    }
  }

  instance_destroy(id);
}
