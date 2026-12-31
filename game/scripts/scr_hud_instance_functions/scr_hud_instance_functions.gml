/// @function hud_dungeon_link_y()
/// @desc Returns where Link's marker belongs on the dungeon progress bar.
/// @self Id.Instance
/// @return {Real} Y position on the HUD
function hud_dungeon_link_y() {
  return dungeon_y + 23 + (max(global.level.Index - 1, 0) * 10) + (global.save_level ? 4 : 0) + (global.level.Index == DUNGEON_LEVEL.AGHANIM2 ? 5 : 0);
}

/// @function hud_update_low_health_pulse()
/// @desc Fades the hearts to red and back once. A change of health_low_pulse_dir to 1 starts the pulse.
/// @self Id.Instance
function hud_update_low_health_pulse() {
  if (health_low_pulse_dir == 0)
    return;

  health_low_pulse += (health_low_pulse_dir * 0.075);

  if (health_low_pulse >= 1) {
    health_low_pulse = 1;
    health_low_pulse_dir = -1;
  }

  if (health_low_pulse <= 0) {
    health_low_pulse = 0;
    health_low_pulse_dir = 0;
  }

  // Less green and blue turns the white tint red
  var _gb = (1 - health_low_pulse) * 255;
  health_low_pulse_color = make_color_rgb(255, _gb, _gb);
}

/// @function hud_update_secret_alert()
/// @desc Shows the alert of the Pendant of Secrets if the current room has a hidden door.
/// @self Id.Instance
function hud_update_secret_alert() {
  // This variable gets set at the end of camera room transition and after adding item to inventory.
  // An open dialogue only delays the check
  if (!check_pendent_secret || instance_exists(obj_dialogue_box))
    return;

  check_pendent_secret = false;

  if (!pendant_check(PENDANT.SECRETS))
    return;

  // Make sure we're not in a secret Room
  if (global.level.Rooms[global.current_room_index].secret != -1)
    return;

  with (obj_door) {
    if (room_index == global.current_room_index && (Status == DOOR_STATUS.SECRET_CLOSED || secret_type == SECRET_DOOR.ILLUSION)) {
      var _inst = instance_create_layer(obj_camera.X + 100, obj_camera.Y + 64, "System", obj_pendant_alert);
      _inst.image_index = PENDANT.SECRETS;
      break;
    }
  }
}

/// @function hud_update_health_refill()
/// @desc Fills the hearts by a quarter at a time. Link already has the health: add_health is the part that the
/// HUD does not show yet.
/// @self Id.Instance
function hud_update_health_refill() {
  // Alarm 1 is only a timer between two steps
  if (add_health <= 0 || alarm[1] > 0)
    return;

  // One sound for each full heart
  if (add_health_sound_counter == 0)
    audio_play_sound(snd_health_refill, 1, false);
  add_health_sound_counter = (add_health_sound_counter + 1) mod 4;

  add_health -= 0.25;

  if (add_health <= 0) {
    add_health = 0;
    add_health_sound_counter = 0;
  } else {
    alarm[1] = 2;
  }
}

/// @function hud_update_magic_refill()
/// @desc Fills the magic meter by one point at a time. Like add_health, add_magic is the part that the HUD
/// does not show yet.
/// @self Id.Instance
function hud_update_magic_refill() {
  if (add_magic <= 0)
    return;

  // The meter already looks full
  if (global.inventory.ItemData[ITEM_CLASS.MAGIC].Amount - add_magic == MAGIC_AMOUNT_MAX) {
    add_magic = 0;
    add_magic_sound_counter = 0;
    return;
  }

  // Alarm 2 is only a timer between two steps
  if (alarm[2] > 0)
    return;

  if (add_magic_sound_counter == 0) {
    audio_stop_sound(snd_magic_meter);
    audio_play_sound(snd_magic_meter, 1, false);
  }
  add_magic_sound_counter = (add_magic_sound_counter + 1) mod 4;

  add_magic -= 1;

  if (add_magic == 0)
    add_magic_sound_counter = 0;
  else
    alarm[2] = 2;
}

/// @function hud_update_rupee_count()
/// @desc Adds or removes rupees little by little. Unlike health and magic, the inventory itself changes here:
/// add_rupees is what Link still gets, or still has to pay if it is negative.
/// @self Id.Instance
function hud_update_rupee_count() {
  if (add_rupees == 0)
    return;

  // Large amounts count faster
  var _abs_value = abs(add_rupees);
  var _increment = sign(add_rupees) * (_abs_value >= 500 ? 20 : (_abs_value >= 100 ? 5 : 1));

  add_rupees -= _increment;

  // Play the sound when the last one ended, or over it after 10 frames
  if (!audio_is_playing(snd_rupee_get_register)) {
    audio_play_sound(snd_rupee_get_register, 1, false);
  } else {
    add_rupees_count++;
    if (add_rupees_count >= 10) {
      audio_play_sound(snd_rupee_get_register, 1, false);
      add_rupees_count = 0;
    }
  }

  var _inv_rupees = global.inventory.ItemData[ITEM_CLASS.RUPEE];

  _inv_rupees.Amount = max(_inv_rupees.Amount + _increment, 0);

  // Stop at both limits, whatever is left to count
  if (_inv_rupees.Amount == 0) {
    add_rupees = 0;
    add_rupees_count = 0;
  }

  if (CHALLENGE_MAX_RUPEES != -1 && _inv_rupees.Amount >= CHALLENGE_MAX_RUPEES) {
    _inv_rupees.Amount = CHALLENGE_MAX_RUPEES;
    add_rupees = 0;
    add_rupees_count = 0;
  }
}

/// @function hud_update_level_name()
/// @desc Fades the name of the level in and out. Alarm 0 starts the fade out.
/// @self Id.Instance
function hud_update_level_name() {
  if (!show_level_name)
    return;

  show_level_name_alpha += (0.05 * show_level_name_fade_dir);

  if (show_level_name_fade_dir == 1 && show_level_name_alpha >= 1) {
    show_level_name_alpha = 1;
    if (!show_level_name_pause) {
      alarm[0] = 120;
      show_level_name_pause = true;
    }
  }

  if (show_level_name_fade_dir == -1 && show_level_name_alpha <= 0) {
    show_level_name_alpha = -3; // Same pause as in the Create event
    show_level_name_fade_dir = 1;
    show_level_name = false;
  }
}

/// @function hud_update_display_values()
/// @desc Prepares the numbers, colors and map settings that the Draw event shows.
/// @self Id.Instance
function hud_update_display_values() {
  var _item_data = global.inventory.ItemData;

  magic_w = _item_data[ITEM_CLASS.MAGIC].Amount - add_magic;
  rupees_str = score_text(_item_data[ITEM_CLASS.RUPEE].Amount, 4);

  // Values that cannot get any higher have their own color
  attack_color = obj_link.attack_points == 8 ? #F8C800 : c_white;
  defense_color = obj_link.defense_points == 8 ? #F8C800 : c_white;
  arrows_color = _item_data[ITEM_CLASS.ARROWS].Amount[0] == inventory_max_amount(ITEM_CLASS.ARROWS) ? #C00000 : c_white;
  bombs_color = _item_data[ITEM_CLASS.BOMBS].Amount[0] == inventory_max_amount(ITEM_CLASS.BOMBS) ? #C00000 : c_white;

  global.map_hidden = curse_check(CURSE_EFFECTS.MAP_NOT_VISIBLE) || global.challenges[CHALLENGES.NO_MAP];

  map_owned = _item_data[ITEM_CLASS.MAP].Owns[0] || obj_link.standing_on_map;
  compass_owned = _item_data[ITEM_CLASS.COMPASS].Owns[0] || obj_link.standing_on_compass;
  direction_pendant = map_direction_pendant_active();

  // The Pendant of Direction works like both items
  draw_map = map_owned || direction_pendant;
  draw_compass = compass_owned || direction_pendant;
}

/// @function hud_update_speedrun_hash()
/// @desc Updates the pixels that show the hash of the game files, mixed with the health on screen and the
/// number of hearts.
/// @self Id.Instance
function hud_update_speedrun_hash() {
  var _hash = hash_with_values(global.file_hash, [max(LINK_HEALTH - add_health, 0), global.inventory.ItemData[ITEM_CLASS.HEART_PIECE].Amount]);
  fill_pixel_buffer(pix_buf, _hash, pixel_count);

  if (!surface_exists(pix_surf))
    pix_surf = surface_create(1, pixel_count); // Surfaces can be lost
  buffer_set_surface(pix_buf, pix_surf, 0);
}

/// @function hud_update_speedrun_times()
/// @desc Gets the current time and the splits that the timers compare.
/// @self Id.Instance
function hud_update_speedrun_times() {
  // The time stands still when Link is dead or the game is beaten
  if (global.link_dead == true) {
    ingame_time = ingame_time_storage;
  } else {
    ingame_time = time_playing_total();
    ingame_time_storage = ingame_time;
  }
  if (global.game_beaten)
    ingame_time = global.time_playing_total_end;

  run_splits = global.current_splits;
  current_splits_length = array_length(run_splits);
  run_personal_best = global.personal_best_splits;
  run_best_segments = global.best_segment_times;
}

/// @function hud_draw_level_name()
/// @desc Draws the name of the level in the middle of the screen.
/// @self Id.Instance
function hud_draw_level_name() {
  draw_set_halign(fa_center);
  draw_set_font(global.font_blue);
  draw_set_alpha(show_level_name_alpha);
  draw_text(obj_camera.X + 128, obj_camera.Y + 100, text_get(global.dungeon_names[global.level.Index]));
  draw_set_alpha(1);
}

/// @function hud_draw_hearts()
/// @desc Draws the heart containers and Link's health in them.
/// @self Id.Instance
function hud_draw_hearts() {
  draw_sprite_ext(spr_hud_life, 0, main_side + 15, 3, 1, 1, 0, health_low_pulse_color, 1);

  // Draw empty containers first
  for (var i = 0; i < global.inventory.ItemData[ITEM_CLASS.HEART_PIECE].Amount; i++)
    draw_sprite_ext(spr_hud_heart, 0, hearts_x[i], hearts_y[i], 1, 1, 0, health_low_pulse_color, 1);

  var _health_to_draw = max(LINK_HEALTH - add_health, 0);

  var _full_hearts = floor(_health_to_draw);
  for (var i = 0; i < _full_hearts; i++)
    draw_sprite_ext(spr_hud_heart, 4, hearts_x[i], hearts_y[i], 1, 1, 0, health_low_pulse_color, 1);

  // Last heart piece. Anything above 0 shows at least a quarter, so that Link never looks dead while he is alive
  _health_to_draw -= _full_hearts;
  if (_health_to_draw > 0) {
    var _quarters = (_health_to_draw < 0.25 ? 1 : clamp(floor(_health_to_draw * 4), 0, 3));
    draw_sprite_ext(spr_hud_heart, _quarters, hearts_x[_full_hearts], hearts_y[_full_hearts], 1, 1, 0, health_low_pulse_color, 1);
  }
}

/// @function hud_draw_equipped_item()
/// @desc Draws the equipped item and its amount.
/// @self Id.Instance
function hud_draw_equipped_item() {
  if (!INVENTORY_ITEM_IS_EQUIPED)
    return;
  if (INVENTORY_EQUIPED_ITEM == -1)
    return;

  var _item_class = INVENTORY_EQUIPED_ITEM.ItemClass;
  var _obj_index = obj_index_from_item_class(_item_class);
  if (_obj_index == -1)
    return;

  var _sprite = object_get_sprite(_obj_index);
  var _item_index = INVENTORY_EQUIPED_ITEM.ItemIndex;
  var _offset = inventory_get_pos_offset(_sprite, _item_index);
  draw_sprite(_sprite, _item_index, item_x + _offset[0] + 3, item_y + _offset[1] + 2);

  // Items with charges always show their amount, even if it is 0 or 1
  var _item_amount = INVENTORY_EQUIPED_ITEM.Amount;
  if (global.item_data[_item_class].Type == ITEM_TYPE.INV_CHRG || _item_amount > 1) {
    draw_set_font(global.font_item_values);
    draw_set_halign(fa_right);
    draw_text(item_x + 19, item_y + 12, string(_item_amount));
    draw_set_halign(fa_left);
  }
}

/// @function hud_draw_numbers()
/// @desc Draws the numbers next to the equipped item: keys, rupees, attack, defense, arrows and bombs.
/// @self Id.Instance
function hud_draw_numbers() {
  var _item_data = global.inventory.ItemData;

  draw_set_font(global.font_numbers);

  if (_item_data[ITEM_CLASS.MASTER_KEY].Owns[0])
    draw_sprite(spr_hud_infinite, 0, keys_x, keys_y + 1);
  else
    draw_text(keys_x, keys_y, string(_item_data[ITEM_CLASS.KEY].Amount));

  draw_text(rupees_x, rupees_y, rupees_str);

  draw_set_color(attack_color);
  draw_text(attack_x, attack_y, string(obj_link.attack_points));
  draw_set_color(defense_color);
  draw_text(defense_x, defense_y, string(obj_link.defense_points));

  draw_set_color(arrows_color);
  draw_text(arrows_x, arrows_y, score_text(_item_data[ITEM_CLASS.ARROWS].Amount[0], 2));
  draw_set_color(bombs_color);
  draw_text(bombs_x, bombs_y, score_text(_item_data[ITEM_CLASS.BOMBS].Amount[0], 2));

  draw_set_color(c_white);
}

/// @function hud_draw_equipment()
/// @desc Draws the equipment and the pendants. Frame 0 of most sprites is the empty slot.
/// @self Id.Instance
function hud_draw_equipment() {
  var _item_data = global.inventory.ItemData;

  // 1st row. Equipment that Link does not have has index -1
  draw_sprite(spr_hud_sword, _item_data[ITEM_CLASS.SWORD].Index + 1, sword_x, sword_y);
  draw_sprite(spr_hud_tunic, max(_item_data[ITEM_CLASS.TUNIC].Index, 0), tunic_x, tunic_y);
  draw_sprite(spr_hud_shield, _item_data[ITEM_CLASS.SHIELD].Index + 1, shield_x, shield_y);

  // 2nd row
  draw_sprite(spr_hud_map, draw_map ? 1 : 0, map_item_x, map_item_y);
  draw_sprite(spr_hud_compass, draw_compass ? 1 : 0, compass_x, compass_y);
  draw_sprite(spr_hud_gloves, _item_data[ITEM_CLASS.GLOVES].Index + 1, gloves_x, gloves_y);

  // 3rd row. The moon pearl shows which color of the switch blocks is active
  draw_sprite(spr_hud_moon_pearl, _item_data[ITEM_CLASS.MOON_PEARL].Owns[0] ? (global.level.switch_block_active_color + 1) : 0, moon_pearl_x, moon_pearl_y);
  draw_sprite(spr_hud_master_key, _item_data[ITEM_CLASS.MASTER_KEY].Owns[0] ? 1 : 0, master_key_x, master_key_y);
  draw_sprite(spr_hud_lamp, _item_data[ITEM_CLASS.LAMP].Index + 1, lamp_x, lamp_y);

  for (var i = 0; i < PENDANT_COUNT; i++)
    draw_sprite((_item_data[ITEM_CLASS.PENDANT].Owns[i] ? spr_hud_pendents : spr_hud_pendents_grey), i, pendants_x[i], pendants_y[i]);
}

/// @function hud_draw_speedrun()
/// @desc Draws the split times of a speedrun. Splits are total times since the start of the run, and a segment
/// is the time between two of them.
/// @self Id.Instance
function hud_draw_speedrun() {
  if (!global.speedrun)
    return;

  // Without a personal best (0 instead of an array), there is nothing to compare with
  if (run_personal_best == 0)
    hud_draw_splits_first_run();
  else
    hud_draw_splits_comparison();
}

/// @function hud_draw_splits_first_run()
/// @desc Draws how long each segment took, and the running time of the current one.
/// @self Id.Instance
function hud_draw_splits_first_run() {
  for (var i = 0; i < current_splits_length; i++) {
    if (hud_split_is_known(i))
      draw_text(split_timers_x, split_timers_y[i], time_str(hud_segment_time(run_splits, i, run_splits[i])));
  }

  // Current segment, unless the run is over
  if (current_splits_length != SPLIT_COUNT)
    draw_text(split_timers_x, split_timers_y[current_splits_length], time_str(hud_segment_time(run_splits, current_splits_length, ingame_time)));
}

/// @function hud_draw_splits_comparison()
/// @desc Draws how far each split is ahead of or behind the personal best, then the current segment and the
/// time to beat.
/// @self Id.Instance
function hud_draw_splits_comparison() {
  for (var i = 0; i < current_splits_length; i++) {
    if (!hud_split_is_known(i))
      continue;

    var _segment = hud_segment_time(run_splits, i, run_splits[i]);
    var _best_segment = hud_segment_time(run_personal_best, i, run_personal_best[i]);
    var _is_record = run_best_segments[i] >= _segment;
    hud_draw_split_delta(i, run_splits[i] - run_personal_best[i], _segment > _best_segment, _is_record);
  }

  // The run is over
  if (current_splits_length == SPLIT_COUNT)
    return;

  var _current = current_splits_length;
  var _is_last = _current == SPLIT_COUNT - 1;
  var _current_segment = hud_segment_time(run_splits, _current, ingame_time);
  var _current_best_segment = hud_segment_time(run_personal_best, _current, run_personal_best[_current]);
  var _delta = ingame_time - run_personal_best[_current];
  var _is_slower = _current_segment > _current_best_segment;

  // Only show the difference once time is lost. Until then, show the running time of the segment
  var _is_behind = _delta > 0 || _is_slower;
  if (_is_behind) {
    hud_draw_split_delta(_current, _delta, _is_slower, false);
  } else if (!_is_last) {
    draw_set_font(global.font_small);
    draw_text(split_timers_x, split_timers_y[_current], time_str(_current_segment));
  }

  // The last row shows the time to beat, until the difference of the last split needs the space
  if (!_is_last || !_is_behind) {
    draw_set_font(global.font_small);
    draw_text(split_timers_x, split_timers_y[SPLIT_COUNT - 1], time_str(run_personal_best[SPLIT_COUNT - 1]));
  }
}

/// @function hud_split_is_known(_split)
/// @desc Checks whether a segment has a start and an end. Older saves can have unknown splits, saved as 0.
/// @self Id.Instance
/// @param {Real} _split Index of the split that ends the segment
/// @return {Bool} True if both are known
function hud_split_is_known(_split) {
  return run_splits[_split] != 0 && (_split == 0 || run_splits[_split - 1] != 0);
}

/// @function hud_draw_split_delta(_split, _delta, _is_slower, _is_record)
/// @desc Draws the difference to the personal best. Red is behind and green is ahead. The dark colors mean that
/// this segment lost time, the light ones that it gained time, and gold that it is the best one ever.
/// @self Id.Instance
/// @param {Real} _split Index of the split
/// @param {Real} _delta Time compared to the personal best. Above 0 is behind
/// @param {Bool} _is_slower True if the segment took longer than in the personal best
/// @param {Bool} _is_record True if the segment is at least as fast as the best one so far
function hud_draw_split_delta(_split, _delta, _is_slower, _is_record) {
  if (_is_record)
    draw_set_font(global.font_small_gold);
  else if (_delta > 0)
    draw_set_font(_is_slower ? global.font_small_dark_red : global.font_small_light_red);
  else
    draw_set_font(_is_slower ? global.font_small_dark_green : global.font_small_light_green);

  draw_text(split_timers_x, split_timers_y[_split], string_concat(_delta > 0 ? "+" : "-", time_str(abs(_delta))));
}

/// @function hud_draw_dungeon_icons()
/// @desc Draws the dungeon progress bar.
/// @self Id.Instance
function hud_draw_dungeon_icons() {
  // Speedruns need the space for the split times, so they only keep the icons that label the splits
  var _icons_x = dungeon_icons_x + (global.speedrun ? 31 : 0);
  var _first_boss = global.speedrun ? 0 : BossesDefeated;

  for (var i = _first_boss; i < 3; i++)
    draw_sprite(spr_hud_dungeon_icons, 0, _icons_x, dungeon_icons_y[i]);

  draw_sprite(spr_hud_dungeon_icons, 1, _icons_x, dungeon_icons_y[3]); // Village
  draw_sprite(spr_hud_dungeon_icons, 2, _icons_x, dungeon_icons_y[4]); // Mines

  if (global.speedrun)
    return;

  // Saves
  for (var i = 5; i <= 9; i++)
    draw_sprite(spr_hud_dungeon_icons, 3, dungeon_icons_x_save, dungeon_icons_y[i]);

  // Dungeon Link
  draw_sprite(global.link_spr_dungeon_icon, 0, dungeon_link_x, dungeon_link_y);
}

/// @function hud_draw_ending_fade()
/// @desc Fades out the left part of the HUD at the end of the game.
/// @self Id.Instance
function hud_draw_ending_fade() {
  var _left = hud_left;

  with (obj_aghanim_end) {
    if (exiting) {
      draw_set_alpha(exit_fade);
      draw_set_color(0);
      draw_rectangle(_left, 0, 0, CAM_H, false);
    }

    draw_set_alpha(1);
    draw_set_color(#FFFFFF);
  }
}

/// @function hud_draw_small_map()
/// @desc Draws the small map.
/// @self Id.Instance
function hud_draw_small_map() {
  // Small map
  if (!global.map_hidden) {
    if (draw_map)
      draw_sprite_ext(global.level.map_sprite_all, 0, small_map_x, small_map_y, 0.25, 0.25, 0, c_white, main_alpha);

    draw_sprite_ext(global.level.map_sprite_explored, 0, small_map_x, small_map_y, 0.25, 0.25, 0, c_white, main_alpha);

    if (draw_compass) {
      draw_sprite_ext(global.level.map_sprite_doors_explored, 0, small_map_x, small_map_y, 0.25, 0.25, 0, c_white, main_alpha);
      if (draw_map)
        draw_sprite_ext(global.level.map_sprite_doors_all, 0, small_map_x, small_map_y, 0.25, 0.25, 0, c_white, main_alpha);
    }

    // Small map Link
    draw_sprite(spr_link_map, 0, small_map_x + map_get_coordinate_small(obj_link.house_inside ? obj_link.house_old_x : obj_link.x) - 0.5, small_map_y + map_get_coordinate_small(obj_link.house_inside ? obj_link.house_old_y : obj_link.y) - 0.5);
  }
}
