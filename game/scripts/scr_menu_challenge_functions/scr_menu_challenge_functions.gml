/// @function menu_any_challenge_active()
/// @desc Checks whether any challenge is turned on.
/// @return {Bool} True if at least one is on
function menu_any_challenge_active() {
  for (var i = 0; i < array_length(global.challenge_options); i++) {
    if (global.challenge_options[i] > 0)
      return true;
  }
  for (var i = 0; i < array_length(global.challenges); i++) {
    if (global.challenges[i])
      return true;
  }
  return false;
}

/// @function menu_draw_challenge_skull(_row, _win_x, _y)
/// @desc Draws a skull next to the row while a challenge is on.
/// @param {Struct} _row Menu row struct, as made by menu_item
/// @param {Real} _win_x X position of the menu window
/// @param {Real} _y Y position of the row
function menu_draw_challenge_skull(_row, _win_x, _y) {
  if (menu_any_challenge_active())
    draw_sprite(spr_large_map_boss, 0, _win_x + 95, _y + 1);
}

/// @function menu_cycle_challenge_option(_row)
/// @desc Switches a challenge option to its next level.
/// @param {Struct} _row Menu row struct, as made by menu_item
function menu_cycle_challenge_option(_row) {
  var _levels = array_length(global.challenge_option_info[_row.option].titles);
  global.challenge_options[_row.option] = (global.challenge_options[_row.option] + 1) mod _levels;
  audio_play_sound(snd_text_done, 1, false);
}

/// @function menu_challenge_option_title(_row)
/// @desc Returns the description of a challenge option's current level.
/// @param {Struct} _row Menu row struct, as made by menu_item
/// @return {String} The description
function menu_challenge_option_title(_row) {
  return text_get(global.challenge_option_info[_row.option].titles[global.challenge_options[_row.option]]);
}

/// @function menu_draw_challenge_option(_row, _win_x, _y)
/// @desc Draws the bar of a challenge option. Most bars shrink as the challenge gets harder; the rest
/// grow.
/// @param {Struct} _row Menu row struct, as made by menu_item
/// @param {Real} _win_x X position of the menu window
/// @param {Real} _y Y position of the row
function menu_draw_challenge_option(_row, _win_x, _y) {
  var _option = _row.option;
  var _level = global.challenge_options[_option];
  var _x = _win_x + 103.5;
  _y += 3;

  switch (_option) {
    case CHALLENGE_OPTION.MAX_RUPEES:
      draw_sprite_stretched(spr_challenge_options, _option, _x + 0.5, _y, 8 * (4 - _level), 8);
      break;
    case CHALLENGE_OPTION.SHOP_PRICES:
      draw_sprite_stretched(spr_challenge_options, _option, _x + 0.5, _y, 8 * (_level + 1), 8);
      break;
    case CHALLENGE_OPTION.DARKNESS:
      if (_level == CHALLENGE_OPTION_DARKNESS.NO_LIGHTS)
        draw_sprite(spr_challenge_options, 9, _x, _y);
      else
        draw_sprite_stretched(spr_challenge_options, _option, _x, _y, 8 * (4 - _level), 8);
      break;
    case CHALLENGE_OPTION.STARTING_HEARTS:
    case CHALLENGE_OPTION.HEARTS_MAX:
    case CHALLENGE_OPTION.DEFENSE:
    case CHALLENGE_OPTION.INVENTORY:
      draw_sprite_stretched(spr_challenge_options, _option, _x, _y, 8 * (4 - _level), 8);
      break;
    default:
      draw_sprite_stretched(spr_challenge_options, _option, _x, _y, 8 * (_level + 1), 8);
      break;
  }
}

/// @function menu_toggle_challenge(_row)
/// @desc Turns a challenge on or off.
/// @param {Struct} _row Menu row struct, as made by menu_item
function menu_toggle_challenge(_row) {
  global.challenges[_row.challenge] = !global.challenges[_row.challenge];
  audio_play_sound(snd_text_done, 1, false);
}

/// @function menu_challenge_title(_row)
/// @desc Returns the description of a challenge.
/// @param {Struct} _row Menu row struct, as made by menu_item
/// @return {String} The description
function menu_challenge_title(_row) {
  return text_get(global.challenge_info[_row.challenge].title);
}

/// @function menu_draw_challenge_checkbox(_row, _win_x, _y)
/// @desc Draws the checkbox of a challenge.
/// @param {Struct} _row Menu row struct, as made by menu_item
/// @param {Real} _win_x X position of the menu window
/// @param {Real} _y Y position of the row
function menu_draw_challenge_checkbox(_row, _win_x, _y) {
  var _on = global.challenges[_row.challenge];
  draw_sprite(_on ? spr_checkbox : spr_check_box_innactive, _on ? 1 : 0, _win_x + 103, _y + 2);
}
