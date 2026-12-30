// Feather disable GM2064

enum DIALOGUE_BOX_STATUS {
  INIT_FIRST_LINES,
  NEXT_LINE_WAIT,
  SHIFT_LINE,
  SHIFT_DELAY,
  INPUT,
  CLOSE
}

enum DB_SCRIPT_CODE {
  DIALOGUE,
  DIALOGUE_YES_NO,
  DIALOGUE_BUY,
  DIALOGUE_CHESS_END,
  DIALOGUE_NO_SOUND,
  IF_GOTO,
  ERROR,
  END
}

#macro DIALOGUE_BOX_W 200
#macro DIALOGUE_BOX_H 62
#macro DIALOGUE_BOX_W_CURSE 232
#macro DIALOGUE_BOX_H_CURSE 52

global.db_inst = noone;
global.db_exit_code = 0;

global.db_msg_box_queue = ds_queue_create();
