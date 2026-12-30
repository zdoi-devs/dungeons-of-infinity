/// @description obj_dialogue_box End Step Event

if (camera_exists) {
  if (obj_camera.room_transition != DIR_NONE || obj_link.state == LINK_STATE.AUTO_MOVE)
    exit;

  // Other code can change Link's state or unpause the game while the box is open, so set both again
  if (obj_link.state != LINK_STATE.DIALOGUE || !global.paused) {
    with (obj_link)
      link_update_state(LINK_STATE.DIALOGUE);
    global.paused = true;
  }
}

if (script_next) {
  script_next = false;
  dialogue_box_run_script();
}

switch (Status) {
  case DIALOGUE_BOX_STATUS.INIT_FIRST_LINES:
    dialogue_box_show_first_lines();
    break;

  case DIALOGUE_BOX_STATUS.NEXT_LINE_WAIT:
    dialogue_box_wait_for_player();
    break;

  case DIALOGUE_BOX_STATUS.SHIFT_LINE:
    dialogue_box_scroll();
    break;

  case DIALOGUE_BOX_STATUS.SHIFT_DELAY:
    surface_shift_delay--;
    if (surface_shift_delay == 0)
      Status = surface_shift_delay_last_state;
    break;

  case DIALOGUE_BOX_STATUS.INPUT:
    dialogue_box_update_question();
    break;

  case DIALOGUE_BOX_STATUS.CLOSE:
    dialogue_box_close();
    break;
}
