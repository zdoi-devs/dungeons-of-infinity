/// @description obj_wish_stone Step Event

event_inherited();

switch (state) {
  case PICKUP_OBJ_STATE.STOPPED:

    pickup_obj_reset_to_item(obj_item_wish_stone);

    break;
}
