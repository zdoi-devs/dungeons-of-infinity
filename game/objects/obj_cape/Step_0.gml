/// @description obj_cape Step Event

x = obj_link.x;
y = obj_link.y;

if (global.paused || obj_camera.room_transition != DIR_NONE || obj_link.state == LINK_STATE.AUTO_MOVE || obj_link.state == LINK_STATE.IDLE || obj_link.state == LINK_STATE.FALLING || obj_link.state == LINK_STATE.WARPING)
  obj_inc_alarms();

if (obj_link.house_entering || obj_link.house_leaving)
  instance_destroy(id);

if (INVENTORY_NO_ITEM_IS_EQUIPED) {
  instance_destroy(id);
} else if (INVENTORY_EQUIPED_ITEM.ItemClass != ITEM_CLASS.CAPE) {
  instance_destroy(id);
}
