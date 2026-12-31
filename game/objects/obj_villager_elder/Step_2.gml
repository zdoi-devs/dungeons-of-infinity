/// @description obj_villager_elder End Step Event

event_inherited();

if (db_started_grand_child && !instance_exists(global.db_inst) && response_index == -1) {
  global.paused = true;
  with (obj_link) {
    link_update_state(LINK_STATE.IDLE);
  }
}
