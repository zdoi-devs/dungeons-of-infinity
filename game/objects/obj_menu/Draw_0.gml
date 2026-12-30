/// @description obj_menu Draw Event

if (instance_exists(error_msg_inst))
  exit;

draw_set_halign(fa_left);

// Main window. The draw functions return the title, because pages can change it (such as for unsaved
// changes, or the description of the selected challenge)
var _main_title = menu_draw_main_page(menu_title[menu_win_main_menu_index]);

// Options window
draw_set_font(global.menu_font);

var _options_title = menu_title[menu_win_options_menu_index];
if (menu_win_inst_options.visible) {
  switch (menu_win_options_menu_index) {
    // Pages built from rows: label, then the row's value/slider and any extra icons it draws
    default:
      _options_title = menu_draw_options_page(_options_title);
      break;

    // Rows on the left, and the current buttons next to them
    case MENU_INDEX.CONTROLS_GAMEPAD:
      _options_title = menu_draw_options_page(_options_title);
      _options_title = menu_draw_controls(_options_title, INPUT_INDEX.GAMEPAD);
      break;
    case MENU_INDEX.CONTROLS_KEYBOARD:
      _options_title = menu_draw_options_page(_options_title);
      _options_title = menu_draw_controls(_options_title, INPUT_INDEX.KEYBOARD);
      break;

    // Pages without rows
    case MENU_INDEX.NEW_USER:
      menu_draw_new_user();
      break;
    case MENU_INDEX.CHARACTER:
      menu_draw_characters();
      break;
    case MENU_INDEX.STATS:
      menu_draw_stats();
      break;
  }
}

// Selector arrows. The one of the main window stays visible, but grey, while the options window is active
if (menu_selector[menu_win_main_menu_index])
  draw_sprite(menu_win_main_active ? spr_menu_selector_active : spr_menu_selector_innactive, selector_frame, menu_win_inst_main.x + 12, menu_row_y(menu_win_main_menu_index, selector_index_main));
if (menu_active && menu_win_options_active && menu_selector[menu_win_options_menu_index])
  draw_sprite(spr_menu_selector_active, selector_frame, menu_win_inst_options.x + 12, menu_row_y(menu_win_options_menu_index, selector_index_options));

// Titles
draw_set_halign(fa_center);
draw_set_font(menu_win_main_active ? global.menu_font : global.menu_font_innactive);
draw_text(menu_win_inst_title1.x + (menu_win_inst_title1.W / 2), menu_win_inst_title1.y + 8.5, _main_title);

draw_set_font(global.menu_font);
if (menu_win_inst_title2.visible)
  draw_text(menu_win_inst_title2.x + (menu_win_inst_title2.W / 2), menu_win_inst_title2.y + 8.5, _options_title);
