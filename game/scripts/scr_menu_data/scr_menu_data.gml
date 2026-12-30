enum MENU_INDEX {
  NAME_SELECT,
  NEW_GAME,
  CONTINUE_GAME,
  NEW_GAME_START,
  OPTIONS,
  NEW_USER,
  USER,
  USER_DELETE,
  STATS,
  CHEATS,
  CHARACTER,
  GEAR,
  CHALLENGES,
  CONTROLS,
  CONTROLS_GAMEPAD,
  CONTROLS_KEYBOARD,
  SETTINGS,
  CHEAT_WARNING,

  FIRST_GENERATED // Pages built from data at runtime, from menu_new_page_index
}

// Pages of the in-game pause menu (obj_menu_game)
enum GAME_MENU_PAGE {
  MAIN,
  OPTIONS,
  CHEATS,
  CHEAT_WARNING,
  QUIT
}

#macro CHEAT_WARNING_MSG "Cheats make some feats impossible.\n\nThe run stays marked as cheated, even if they are turned off again."

global.new_user_chr_map = ["A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z", "a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k", "l", "m", "n", "o", "p", "q", "r", "s", "t", "u", "v", "w", "x", "y", "z", "0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "-", ".", ",", "!", "@", "#", "$", " ", " ", " ", " ", " ", " ", " ", " ", " "];
global.letter_grid_spacing_w = 13;
global.letter_grid_spacing_h = 18;
global.letter_grid_columns = 13;
global.letter_grid_rows = 6;
global.menu_font = font_add_sprite(spr_font_green, ord(" "), true, 0);
global.menu_font_prop = font_add_sprite(spr_font_green_unprop, ord(" "), false, 0);
global.menu_font_innactive = font_add_sprite(spr_font_grey, ord(" "), true, 0);
global.menu_font_innactive2 = font_add_sprite(spr_font_black, ord(" "), true, 0);
/*
  A menu page lists row structs that are passed to menu_create.
  Each row is dynamically generated; A page's size is simply how many rows it was given.

  Row callbacks are rebound to obj_menu and are always called with the row struct as their first argument,
  so any extra fields given to a row (e.g. { Key: "Inf_Health" }) can be used as that row's data.

  Pages with value rows (toggles/sliders) are editable. Changes apply live so they can be previewed,
  but the values are remembered when the page is opened through a link row. Back puts them back the way
  they were (the Back row reads "Discard" while there are unsaved changes), and only Save keeps them.
*/

#macro MENU_TOP_Y 70 // Y of the first row of a title menu page
#macro MENU_VISIBLE_ROWS 7 // Rows that fit in a window at 16px spacing; longer pages scroll
#macro MENU_SLIDER_W 40
#macro MENU_SLIDER_STEP 0.01
#macro MENU_SLIDER_REPEAT_DELAY 18 // Frames left/right must be held before a slider starts repeating
#macro MENU_SLIDER_REPEAT_RATE 2 // Frames between repeats after that
