/// @function score_text(_value, _digits)
/// @desc Pads a number with leading zeros.
/// @param {Real} _value Number to show
/// @param {Real} _digits Length of the result
/// @return {String} The number as text
function score_text(_value, _digits) {
  // Adds leading '0's and returns string of value
  var _value_str = string(_value);
  return string_repeat("0", _digits - string_length(_value_str)) + _value_str;
}

/// @function hud_set_positions(_main_side)
/// @desc Places every part of the HUD, with the main part on one side and the map on the other.
/// @param {Real} _main_side Side of the main part (DIR_LEFT or DIR_RIGHT)
function hud_set_positions(_main_side) {
  with (obj_hud) {
    if (_main_side == DIR_LEFT)
      main_side = hud_left;
    else
      main_side = hud_right;

    map_side = (main_side == hud_left ? hud_right : hud_left);
    small_map_x = map_side + 4;
    small_map_y = 4;

    hearts_tlx = main_side + 5; // TL = top_y-Left
    hearts_tly = 12;

    // Precalulate all heart positions
    hearts_x = array_create(16);
    hearts_y = array_create(16);
    for (var i = 0; i < 16; i++) {
      hearts_x[i] = hearts_tlx + ((i mod 8) * 8);
      hearts_y[i] = hearts_tly + ((i div 8) * 8);
    }

    mmx = main_side + 4; // Magic Meter
    mmy = hearts_tly + 28;

    item_x = main_side + 4;
    item_y = mmy + 12;

    attack_x = main_side + 39;
    attack_y = 54;
    defense_x = main_side + 60;
    defense_y = 54;

    rupees_x = main_side + 38;
    rupees_y = 67;

    arrows_x = main_side + 10;
    arrows_y = 80;

    bombs_x = main_side + 36;
    bombs_y = 80;

    keys_x = main_side + 61;
    keys_y = 80;

    window1_x = main_side + 3;
    window1_y = 93;

    // 1st row

    sword_x = window1_x + 6;
    sword_y = window1_y + 3;

    tunic_x = window1_x + 26;
    tunic_y = window1_y + 4;

    shield_x = window1_x + 47;
    shield_y = window1_y + 3;

    // 2nd row
    map_item_x = window1_x + 6;
    map_item_y = window1_y + 20;

    compass_x = window1_x + 27;
    compass_y = window1_y + 21;

    gloves_x = window1_x + 47;
    gloves_y = window1_y + 20;

    // 3rd row
    moon_pearl_x = window1_x + 7;
    moon_pearl_y = window1_y + 40;

    lamp_x = window1_x + 49;
    lamp_y = window1_y + 38;

    master_key_x = window1_x + 26;
    master_key_y = window1_y + 38;

    // Precalculate pendants
    for (var i = 0; i < PENDANT_COUNT; i++) {
      pendants_x[i] = main_side + 6 + ((i mod 4) * 15);
      pendants_y[i] = 158 + ((i div 4) * 19);
    }

    // Precalculate Crystals
    crystals_y = 205;
    for (var i = 0; i < 3; i++) {
      crystals_x[i] = main_side + 12 + (i * 19);
    }
    // Precalculate main timer
    timer_y = 205;
    timer_x = main_side + 66;

    dungeon_x = map_side + 2;
    dungeon_y = 73;

    dungeon_link_x = dungeon_x + 12;
    dungeon_link_y = dungeon_y + 31;

    dungeon_icons_x = dungeon_x + 26;
    dungeon_icons_x_save = dungeon_icons_x + 23;

    dungeon_icons_y[0] = dungeon_y + 26; // Boss 1
    dungeon_icons_y[1] = dungeon_icons_y[0] + 40; // Boss 2
    dungeon_icons_y[2] = dungeon_icons_y[1] + 40; // Boss 3
    dungeon_icons_y[3] = dungeon_icons_y[1] - 10; // house
    dungeon_icons_y[4] = dungeon_icons_y[2] - 10; // Mines
    dungeon_icons_y[5] = dungeon_icons_y[0] + 4; // Save 1
    dungeon_icons_y[6] = dungeon_icons_y[5] + 20; // Save 2
    dungeon_icons_y[7] = dungeon_icons_y[6] + 20; // Save 3
    dungeon_icons_y[8] = dungeon_icons_y[7] + 20; // Save 4
    dungeon_icons_y[9] = dungeon_icons_y[8] + 20; // Save 5

    // Precalc split timers
    split_timers_x = dungeon_x + 41;
    for (var i = 0; i < 12; i++) {
      split_timers_y[i] = dungeon_y + 8 + (i * 10);
    }
    split_timers_y[12] = dungeon_y + 133;
  }
}

/// @function hud_segment_time(_splits, _split, _end_time)
/// @desc Returns how long a segment of a speedrun took.
/// @param {Array} _splits Total times of the splits in the same run
/// @param {Real} _split Index of the split that ends the segment
/// @param {Real} _end_time Total time at the end of the segment, or the current time if it is still running
/// @return {Real} Time of the segment
function hud_segment_time(_splits, _split, _end_time) {
  // The first segment starts at 0
  return _split == 0 ? _end_time : (_end_time - _splits[_split - 1]);
}
