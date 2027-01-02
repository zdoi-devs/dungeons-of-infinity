/// @description obj_orb End Step Event

// Feather disable GM2064
switch (state) {
  case PICKUP_OBJ_STATE.PICKED_UP:
    break;

  case PICKUP_OBJ_STATE.TRAVELLING:
    break;

  case PICKUP_OBJ_STATE.DESTROYED:

    switch (Index) {
      case ORB.FIRE:
        instance_create_layer(x, y - 5, "ObjsHighest", obj_fire_ice_tower, { tower_obj: obj_fire_tower });
        break;

      case ORB.ICE:
        instance_create_layer(x, y - 5, "ObjsHighest", obj_fire_ice_tower, { tower_obj: obj_ice_tower });
        break;

      case ORB.FAIRY:

        instance_create_layer(x - 4, y - 5, layer, obj_item_fairy, { from: ITEM_FROM.POT });

        if (chance_roll(0.2)) {
          instance_create_layer(x - 4, y - 5, layer, obj_item_fairy, { from: ITEM_FROM.POT });
        } else if (chance_roll(0.02)) {
          repeat (7) {
            instance_create_layer(x + 4, y - 5, layer, obj_item_fairy, { from: ITEM_FROM.POT });
          }
        } else if (chance_roll(0.001)) {
          repeat (24) {
            instance_create_layer(x + 4, y - 5, layer, obj_item_fairy, { from: ITEM_FROM.POT });
          }
        }

        break;
    }

    instance_create_layer(x, y - 8, "ObjsHighest", obj_poof);

    instance_destroy(id);

    break;
}
