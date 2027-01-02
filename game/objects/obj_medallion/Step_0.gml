/// @description obj_medallion Step Event

if (!global.paused)
  global.paused = true;
if (obj_link.state != LINK_STATE.IDLE) {
  with (obj_link)
    link_update_state(LINK_STATE.IDLE);
}
