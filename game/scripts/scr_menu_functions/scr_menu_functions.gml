/// @function menu_continue_game()
/// @desc Continues the saved game of the current user.
function menu_continue_game() {
  audio_stop_all();
  audio_play_sound(snd_text_done, 1, false);
  global.save_level = true;
  global.is_continuing = true;
  user_load_personal_best();
  room_goto(rm_dungeon);
}

/// @function menu_user_home()
/// @desc Returns the main page for the current user: "Continue" if there is a save, "New Game" otherwise.
/// @return {Enum.MENU_INDEX} The page
function menu_user_home() {
  return global.users[global.user_index].SaveData == -1 ? MENU_INDEX.NEW_GAME : MENU_INDEX.CONTINUE_GAME;
}

/// @function menu_draw_user_name(_row, _win_x, _y)
/// @desc Draws the name of a user slot.
/// @param {Struct} _row Menu row struct, as made by menu_item
/// @param {Real} _win_x X position of the menu window
/// @param {Real} _y Y position of the row
function menu_draw_user_name(_row, _win_x, _y) {
  draw_text(_win_x + 43, _y, global.users[_row.user].Name);
}

/// @function menu_draw_character_preview(_row, _win_x, _y)
/// @desc Draws the selected character next to the row.
/// @param {Struct} _row Menu row struct, as made by menu_item
/// @param {Real} _win_x X position of the menu window
/// @param {Real} _y Y position of the row
function menu_draw_character_preview(_row, _win_x, _y) {
  draw_sprite(global.character_sprites, global.link_character_index, _win_x + 94, _y - 6);
}

/// @function menu_remap_controls(_row)
/// @desc Starts remapping the controls of the device in the row.
/// @param {Struct} _row Menu row struct, as made by menu_item
function menu_remap_controls(_row) {
  // Feather disable once GM2064
  instance_create_layer(-100, -100, "Menu", obj_input_remap, { input_index: _row.input });
}

/// @function menu_reset_controls(_row)
/// @desc Restores the default controls of the device in the row and saves them.
/// @param {Struct} _row Menu row struct, as made by menu_item
function menu_reset_controls(_row) {
  input_profile_reset_bindings(_row.input == INPUT_INDEX.GAMEPAD ? "gamepad" : "keyboard");
  user_save_controls();
  bindings_get_icons(_row.input);
  audio_play_sound(snd_throw, 1, false);
}

/// @function menu_draw_message(_msg, _x, _y, _w, [_centered])
/// @desc Draws the wrapped warning text of pages that set a message.
/// @param {String} _msg Text to draw
/// @param {Real} _x X position on screen
/// @param {Real} _y Y position on screen
/// @param {Real} _w Width to wrap at, in pixels
/// @param {Bool} [_centered] True to center the text
function menu_draw_message(_msg, _x, _y, _w, _centered = false) {
  draw_set_font(global.font_small);
  draw_set_halign(_centered ? fa_center : fa_left);
  draw_text_ext(_x, _y, string_upper(_msg), 9, _w);
  draw_set_halign(fa_left);
}
