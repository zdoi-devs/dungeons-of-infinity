/// @description obj_link Alarm 8 Event - Star stop

stop_star();

with (obj_link)
  link_update_state(LINK_STATE.STANDING);

if (uncurse_after_star) {
  uncurse_after_star = false;
  msg_box(text_get("curse.task_completed"),,, curse_done);
}
