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
  QOL,
  UNSAVED_WARNING,

  FIRST_GENERATED // Pages built from data at runtime, from menu_new_page_index
}

// States of a toggle on a row that has several of them, see menu_cells_row
enum MENU_CELL {
  NONE, // There is nothing to choose in this column
  OFF,
  ON,
  MIXED // Only for rows that control other rows
}

// Pages of the in-game pause menu (obj_menu_game)
enum GAME_MENU_PAGE {
  MAIN,
  OPTIONS,
  QOL,
  CHEATS,
  CHEAT_WARNING,
  QUIT,
  UNSAVED_WARNING
}

#macro CHEAT_WARNING_MSG text_get("menu.cheats.warning")

// Cells of the name entry grid, row by row. The last row holds the buttons, two cells each:
// "!" and "@" are OK, "#" and "$" are Back
global.new_user_chr_map = ["A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z", "a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k", "l", "m", "n", "o", "p", "q", "r", "s", "t", "u", "v", "w", "x", "y", "z", "0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "-", ".", ",", "!", "@", "#", "$", " ", " ", " ", " ", " ", " ", " ", " ", " "];
global.letter_grid_spacing_w = 13;
global.letter_grid_spacing_h = 18;
global.letter_grid_columns = 13;
global.letter_grid_rows = 6;
#macro LETTER_GRID_SPEED 2 // Pixels the crosshair moves per frame
#macro NAME_MAX_LENGTH 8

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
#macro MENU_CHARACTER_COLUMNS 3 // Characters per row on the character page
#macro MENU_COLUMN_W 50 // Pixels between the columns of a page with several toggles per row
#macro MENU_BINDING_COLUMN_W 66 // The same for the controls pages, which need space for the names of the buttons
#macro MENU_BINDING_PROMPT_W 200 // Size of the box that asks for a button
#macro MENU_BINDING_PROMPT_H 64
#macro MENU_BINDING_COLOR #F8C800 // Buttons and keys on the controls pages, which can be changed
#macro MENU_DEFAULT_COLOR #C8A8F8 // Rows of the controls pages that can't be changed
#macro MENU_SAVE_COLOR #78E078
#macro MENU_BACK_COLOR #F88888
#macro MENU_BINDING_VISIBLE_ROWS 5 // Leaves space for the separator of the controls pages
#macro MENU_PICKED_COLOR #588058 // Box behind the toggle in the picked column. Has to stand out in both menus
#macro MENU_COLUMN_NAMES_H 18 // Space above the first row for the names of the columns
#macro MENU_DESCRIPTION_H 23 // Space at the bottom of a page for the separator and the description
#macro MENU_TICKER_DELAY 90 // Frames until a description that does not fit starts to scroll
#macro MENU_TICKER_SPEED 0.75 // Pixels per frame
#macro MENU_TICKER_GAP 48 // Pixels between the end of the description and its next start
#macro MENU_SLIDER_W 40 // Size of the bar of every slider, with its frame
#macro MENU_SLIDER_H 8
#macro MENU_SLIDER_COLOR_FRAME #F8F8F8 // The same as the magic meter of the HUD
#macro MENU_SLIDER_COLOR_FILL #F8C800
#macro MENU_SLIDER_STEP 0.01
#macro MENU_SLIDER_REPEAT_DELAY 18 // Frames left/right must be held before a slider starts repeating
#macro MENU_SLIDER_REPEAT_RATE 2 // Frames between repeats after that

// Every option on the QoL pages of the title and pause menus. Each one is bound to a global variable, which
// obj_init reads from options.ini and settings_save_ini writes back. The text with ".info" after the label is the
// description at the bottom of the page. Options are On or Off, unless they have value_names: the labels of the values
// 0, 1, 2 and so on.
// Entries with a group go on a page of their own named after it, linked under the ungrouped options in the
// order the groups first appear here. Entries with title_only are not in the pause menu, because they change the
// rules of a dungeon that is already built. The enemies have a page with columns instead, see global.alttp_enemies.
global.qol_options = [
  { label: "menu.settings.sfx_cuts_bgm", global_name: "sfx_cuts_bgm" },
  {
    label: "menu.qol.low_health_beep", global_name: "low_health_beep_speed",
    value_names: ["menu.qol.low_health_beep.slow", "menu.qol.low_health_beep.medium", "menu.qol.low_health_beep.fast"]
  },
  { label: "menu.settings.pegasus_boots", global_name: "pegasus_boots" },
  { label: "menu.settings.sword_poke", global_name: "sword_poke" },
  { label: "menu.qol.alttp_hitbox", global_name: "alttp_hitbox" },
  { label: "menu.qol.alttp_lighting", global_name: "alttp_lighting", title_only: true },
  { label: "menu.qol.alttp_boomerang", global_name: "alttp_boomerang", group: "menu.qol.items" },
  { label: "menu.qol.alttp_hookshot", global_name: "alttp_hookshot", group: "menu.qol.items" },
  { label: "menu.qol.hookshot_pull", global_name: "hookshot_pull", group: "menu.qol.items" },
  { label: "menu.qol.alttp_bombs", global_name: "alttp_bombs", group: "menu.qol.items" }
];

/// @function letter_grid_axis(_spacing, _cell_count, _rebound_distance)
/// @desc One axis of the crosshair on the name entry page. The horizontal and vertical movement are
/// independent, but follow the same rules (see letter_grid_step_axis).
/// @constructor
/// @param {Real} _spacing Pixels between two cells
/// @param {Real} _cell_count Number of columns or rows
/// @param {Real} _rebound_distance The crosshair slides back if the key is let go with at least this many
/// pixels left to the next cell
function letter_grid_axis(_spacing, _cell_count, _rebound_distance) constructor {
  spacing = _spacing;
  cell_count = _cell_count;
  rebound_distance = _rebound_distance;

  origin = 0; // Position of the first cell on screen
  pos = 0;
  target = 0; // Position of the cell it is moving to. Same as pos while resting
  cell = 0; // Column or row at pos
  dir = 0; // 1 is right or down, -1 is left or up
  is_rebounding = false;
}
