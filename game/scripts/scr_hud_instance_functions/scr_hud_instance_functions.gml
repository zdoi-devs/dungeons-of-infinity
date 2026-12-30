/// @function hud_dungeon_link_y()
/// @desc Returns where Link's marker belongs on the dungeon progress bar.
/// @self Id.Instance
/// @return {Real} Y position on the HUD
function hud_dungeon_link_y() {
  return dungeon_y + 23 + (max(global.level.Index - 1, 0) * 10) + (global.save_level ? 4 : 0) + (global.level.Index == DUNGEON_LEVEL.AGHANIM2 ? 5 : 0);
}

/// @function hud_draw_equipped_item()
/// @desc Draws the equipped item and its amount.
/// @self Id.Instance
function hud_draw_equipped_item() {
  if (INVENTORY_ITEM_IS_EQUIPED) {
    if (INVENTORY_EQUIPED_ITEM != -1) {
      var _item_class = INVENTORY_EQUIPED_ITEM.ItemClass;

      var _obj_index = obj_index_from_item_class(_item_class);

      if (_obj_index != -1) {
        var _spr_ind = object_get_sprite(_obj_index);

        var _item_ind = INVENTORY_EQUIPED_ITEM.ItemIndex;
        var _offset = inventory_get_pos_offset(_spr_ind, _item_ind);

        var _x = item_x + _offset[0] + 3;
        var _y = item_y + _offset[1] + 2;

        draw_sprite(_spr_ind, _item_ind, _x, _y);

        var _item_amount = INVENTORY_EQUIPED_ITEM.Amount;
        var _draw_amount = global.item_data[_item_class].Type == ITEM_TYPE.INV_CHRG || _item_amount > 1;

        if (_draw_amount) {
          draw_set_font(global.font_item_values);
          draw_set_halign(fa_right);
          draw_text(item_x + 19, item_y + 12, string(_item_amount));
          draw_set_halign(fa_left);
        }
      }
    }
  }
}

/// @function hud_draw_speedrun()
/// @desc Draws the speedrun timer and its splits.
/// @self Id.Instance
function hud_draw_speedrun() {
  if (global.speedrun) {
    // First clean run
    if (run_personal_best == 0) {
      for (var i = 0; i < current_splits_length; i++) {
        // Skip segments that start or end at an unknown split of an older save
        if (run_splits[i] == 0 || (i > 0 && run_splits[i - 1] == 0)) {
          continue;
        }

        time_string = (i == 0) ? run_splits[i] : (run_splits[i] - run_splits[i - 1]);
        draw_text(split_timers_x, split_timers_y[i], time_str(time_string));
      }
      // Draw upcoming split
      if (!(current_splits_length == SPLIT_COUNT)) {
        time_string = (current_splits_length == 0) ? ingame_time : (ingame_time - run_splits[current_splits_length - 1]);
        draw_text(split_timers_x, split_timers_y[current_splits_length], time_str(time_string));
      }
      // Runs compairing to a PB
    } else {
      // Compute and draw comparisons
      for (var i = 0; i < current_splits_length; i++) {
        // Skip segments that start or end at an unknown split of an older save
        if (run_splits[i] == 0 || (i > 0 && run_splits[i - 1] == 0)) {
          continue;
        }

        comparison_delta = run_splits[i] - run_personal_best[i];
        personal_best_segment = (i == 0) ? run_personal_best[i] : (run_personal_best[i] - run_personal_best[i - 1]);
        current_splits_segment = (i == 0) ? run_splits[i] : (run_splits[i] - run_splits[i - 1]);
        if (comparison_delta > 0) {
          comparison_sign = "+";
          if (current_splits_segment > personal_best_segment) {
            draw_set_font(global.font_small_dark_red);
          } else {
            draw_set_font(global.font_small_light_red);
          }
        } else {
          comparison_sign = "-";
          if (current_splits_segment > personal_best_segment) {
            draw_set_font(global.font_small_dark_green);
          } else {
            draw_set_font(global.font_small_light_green);
          }
        }
        if (run_best_segments[i] >= current_splits_segment) {
          draw_set_font(global.font_small_gold);
        }
        draw_text(split_timers_x, split_timers_y[i], string_concat(comparison_sign, time_str(abs(comparison_delta))));
      }
      // Check if upcoming comparison is behind
      if (!(current_splits_length == SPLIT_COUNT)) {
        comparison_delta = ingame_time - run_personal_best[current_splits_length];
        personal_best_segment = (current_splits_length == 0) ? run_personal_best[current_splits_length] : (run_personal_best[current_splits_length] - run_personal_best[current_splits_length - 1]);
        current_splits_segment = (current_splits_length == 0) ? ingame_time : (ingame_time - run_splits[current_splits_length - 1]);
        // Draw upcoming comparison
        if (comparison_delta > 0 || current_splits_segment > personal_best_segment) {
          if (comparison_delta > 0) {
            comparison_sign = "+";
            if (current_splits_segment > personal_best_segment) {
              draw_set_font(global.font_small_dark_red);
            } else {
              draw_set_font(global.font_small_light_red);
            }
          } else {
            comparison_sign = "-";
            draw_set_font(global.font_small_dark_green);
          }
          draw_text(split_timers_x, split_timers_y[current_splits_length], string_concat(comparison_sign, time_str(abs(comparison_delta))));
          // Otherwise, draw upcoming split time
        } else {
          if (!(current_splits_length == SPLIT_COUNT - 1)) {
            draw_set_font(global.font_small);
            if (current_splits_length == 0) {
              draw_text(split_timers_x, split_timers_y[current_splits_length], time_str(ingame_time));
            } else {
              draw_text(split_timers_x, split_timers_y[current_splits_length], time_str(ingame_time - run_splits[current_splits_length - 1]));
            }
          }
        }
        // Draw personal best
        if (!(current_splits_length == SPLIT_COUNT - 1 && (comparison_delta > 0 || current_splits_segment > personal_best_segment))) {
          draw_set_font(global.font_small);
          draw_text(split_timers_x, split_timers_y[SPLIT_COUNT - 1], time_str(run_personal_best[SPLIT_COUNT - 1]));
        }
      }
    }
  }
}

/// @function hud_draw_dungeon_icons()
/// @desc Draws the dungeon progress bar.
/// @self Id.Instance
function hud_draw_dungeon_icons() {
  // Dungeon Icons
  if (!global.speedrun) {
    for (var i = obj_hud.BossesDefeated; i < 3; i++) {
      draw_sprite(spr_hud_dungeon_icons, 0, obj_hud.dungeon_icons_x, obj_hud.dungeon_icons_y[i]);
    }

    draw_sprite(spr_hud_dungeon_icons, 1, obj_hud.dungeon_icons_x, obj_hud.dungeon_icons_y[3]); // Village
    draw_sprite(spr_hud_dungeon_icons, 2, obj_hud.dungeon_icons_x, obj_hud.dungeon_icons_y[4]); // Mines
    // Saves
    for (var i = 5; i <= 9; i++) {
      draw_sprite(spr_hud_dungeon_icons, 3, obj_hud.dungeon_icons_x_save, obj_hud.dungeon_icons_y[i]);
    }

    // Dungeon Link
    draw_sprite(global.link_spr_dungeon_icon, 0, dungeon_link_x, dungeon_link_y);
  } else {
    for (var i = 0; i < 3; i++) {
      draw_sprite(spr_hud_dungeon_icons, 0, obj_hud.dungeon_icons_x + 31, obj_hud.dungeon_icons_y[i]);
    }
    draw_sprite(spr_hud_dungeon_icons, 1, obj_hud.dungeon_icons_x + 31, obj_hud.dungeon_icons_y[3]); // Village
    draw_sprite(spr_hud_dungeon_icons, 2, obj_hud.dungeon_icons_x + 31, obj_hud.dungeon_icons_y[4]); // Mines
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
