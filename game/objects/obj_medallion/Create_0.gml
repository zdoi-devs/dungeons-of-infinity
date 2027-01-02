/// @description obj_medallion Create Event - Magic of a medallion

instance_create_layer(obj_link.x, obj_link.y, "ObjsHighest", obj_fire_tower_multi_explosion);
alarm[0] = 36;
alarm[1] = 150;
obj_camera.alarm[0] = 300; // Shake timer
obj_camera.shake_amount = 0.8;

global.paused = true;
if (instance_exists(obj_sword))
  instance_destroy(obj_sword);
if (instance_exists(obj_rod_cane))
  instance_destroy(obj_rod_cane);
with (obj_link)
  link_update_state(LINK_STATE.IDLE);
