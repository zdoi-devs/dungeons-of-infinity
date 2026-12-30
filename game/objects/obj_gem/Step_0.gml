/// @description obj_gem Step Event

event_inherited();

switch (state) {
  case PICKUP_OBJ_STATE.STOPPED:

    pickup_obj_reset_to_item(obj_item_gem);

    break;
}
