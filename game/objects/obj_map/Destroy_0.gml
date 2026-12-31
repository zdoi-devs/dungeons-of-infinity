/// @description obj_map Destroy Event

sprite_delete(map_sprite);
sprite_delete(link_sprite);
global.map_inst = noone;
global.paused = false;
with (obj_link)
  link_update_state(LINK_STATE.STANDING);
