/// @description obj_menu Draw Event

if (instance_exists(error_msg_inst))
  exit;

draw_set_halign(fa_left);

var _y = 0;

var _main_title = menu_title[menu_win_main_menu_index];
var _options_title = menu_title[menu_win_options_menu_index];

// Draw Main menu

draw_set_font(menu_win_main_active ? global.menu_font : global.menu_font_innactive);

var _main_changed = menu_has_changes(menu_win_main_menu_index);
if (_main_changed)
  _main_title = text_get("menu.unsaved_title", [_main_title]);
for (var i = 0; i < menu_count[menu_win_main_menu_index]; i++) {
  if (!menu_is_row_visible(menu_win_main_menu_index, i))
    continue;
  var _row = menu[menu_win_main_menu_index][i];
  var _row_y = menu_row_y(menu_win_main_menu_index, i);
  draw_text(menu_win_inst_main.x + 32, _row_y, menu_row_label(_row, _main_changed));
  if (_row.on_draw != undefined)
    _row.on_draw(_row, menu_win_inst_main.x, _row_y);
}
menu_draw_scroll_arrows(menu_win_main_menu_index, menu_win_inst_main.x + menu_win_inst_main.W - 16, MENU_TOP_Y, menu_win_inst_main.y + menu_win_inst_main.H - 22);

// Draw Options menu

draw_set_font(global.menu_font);

var _pos_x, _pos_y;
if (menu_win_inst_options.visible) {
  switch (menu_win_options_menu_index) {
    // Pages built from rows: label, then the row's value/slider and any extra icons it draws
    default:
      _options_title = menu_draw_options_page(_options_title);
      break;

    case MENU_INDEX.NEW_USER:
      menu_draw_new_user();
      break;

    case MENU_INDEX.CHARACTER:
      for (var i = 0; i < LINK_CHARACTERS; i++) {
        _pos_x = menu_win_inst_options.x + 24 + ((i mod 3) * 42);
        _pos_y = menu_win_inst_options.y + 21 + ((i div 3) * 48);
        draw_sprite(global.character_sprites, i, _pos_x, _pos_y);
        if (i == global.link_character_index)
          draw_sprite(spr_character_selector, 0, _pos_x - 3, _pos_y - 2);
      }

      break;

    case MENU_INDEX.STATS:
      menu_draw_stats();
      break;
  }

  // Extra drawing stuff. If menu has to be drawn, plus other things need to be drawn too
  switch (menu_win_options_menu_index) {
    case MENU_INDEX.CONTROLS_GAMEPAD:
      _options_title = menu_draw_controls_gamepad(_options_title);
      break;

    case MENU_INDEX.CONTROLS_KEYBOARD:
      _options_title = menu_draw_controls_keyboard(_options_title);
      break;
  }
}

if (menu_selector[menu_win_main_menu_index])
  draw_sprite(menu_win_main_active ? spr_menu_selector_active : spr_menu_selector_innactive, selector_frame, menu_win_inst_main.x + 12, menu_row_y(menu_win_main_menu_index, selector_index_main));
if (menu_active && menu_win_options_active && menu_selector[menu_win_options_menu_index])
  draw_sprite(spr_menu_selector_active, selector_frame, menu_win_inst_options.x + 12, menu_row_y(menu_win_options_menu_index, selector_index_options));

draw_set_halign(fa_center);
draw_set_font(menu_win_main_active ? global.menu_font : global.menu_font_innactive);
draw_text(menu_win_inst_title1.x + (menu_win_inst_title1.W / 2), menu_win_inst_title1.y + 8.5, _main_title);

draw_set_font(global.menu_font);
if (menu_win_inst_title2.visible)
  draw_text(menu_win_inst_title2.x + (menu_win_inst_title2.W / 2), menu_win_inst_title2.y + 8.5, _options_title);

