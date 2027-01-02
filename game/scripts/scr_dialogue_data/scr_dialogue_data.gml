// Feather disable GM2064

enum DIALOGUE_BOX_STATUS {
  INIT_FIRST_LINES,
  NEXT_LINE_WAIT,
  SHIFT_LINE,
  SHIFT_DELAY,
  INPUT,
  CLOSE
}

// A dialogue script is a grid with one row per step. Column 0 holds one of these codes, and the code decides
// what the other columns mean. "Row" is always the number of the row to continue with:
//
//   Code                 Column 1                       Column 2       Column 3        Column 4
//   DIALOGUE             text, or method that returns it  row
//   DIALOGUE_NO_SOUND    text, or method that returns it  row
//   DIALOGUE_YES_NO      text, or method that returns it  row for yes    row for no
//   DIALOGUE_BUY         text, or method that returns it  row for buy    row for no      row for info
//   DIALOGUE_CHESS_END   text, or method that returns it  row, choice 0  row, choice 1   row, choice 2
//   IF_GOTO              method that returns a bool       row if true    row if false
//   ERROR                row (plays the error sound)
//   END                  value for global.db_exit_code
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

#macro DB_SCRIPT_COLUMNS 5

#macro DIALOGUE_BOX_W 200
#macro DIALOGUE_BOX_H 62
#macro DIALOGUE_BOX_W_CURSE 232
#macro DIALOGUE_BOX_H_CURSE 52

global.db_inst = noone;
global.db_exit_code = 0;

global.db_msg_box_queue = ds_queue_create();

// Dialogue codes that end with a question. text_key is the line with all choices, and arrow_x the position of
// the arrow in front of each choice, relative to the center of the box. Codes without a question stay undefined.
global.db_questions = array_create(DB_SCRIPT_CODE.END + 1, undefined);
global.db_questions[DB_SCRIPT_CODE.DIALOGUE_YES_NO] = { text_key: "dialogue.choice.yes_no", arrow_x: [-25, 6] };
global.db_questions[DB_SCRIPT_CODE.DIALOGUE_BUY] = { text_key: "dialogue.choice.buy", arrow_x: [-52, -21, 24] };
global.db_questions[DB_SCRIPT_CODE.DIALOGUE_CHESS_END] = { text_key: "dialogue.choice.chess_end", arrow_x: [-72, -23, 14] };
