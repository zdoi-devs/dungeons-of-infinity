/// @description obj_villager_elder Alarm 2 Event - Start the dialogue

db_init = true;

global.paused = true;
with (obj_link) {
  link_update_state(LINK_STATE.IDLE);
}
