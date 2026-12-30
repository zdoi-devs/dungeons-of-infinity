/// @function link_sprites_load()
/// @desc Loads the sprite sheet and palette of every playable character, including custom ones.
function link_sprites_load() {
  global.link_character_spr[LINK_CHARACTER.LINK] = (global.xmas ? spr_link_character_link_xmas : spr_link_character_link);
  global.link_character_spr[LINK_CHARACTER.GIRL] = spr_link_character_girl;
  global.link_character_spr[LINK_CHARACTER.MONKEY] = spr_link_character_monkey;
  global.link_character_spr[LINK_CHARACTER.FROG] = spr_link_character_frog;
  global.link_character_spr[LINK_CHARACTER.FOX] = spr_link_character_fox;
  global.link_character_spr[LINK_CHARACTER.PENGUIN] = spr_link_character_penguin;
  global.link_character_spr[LINK_CHARACTER.RABBIT] = spr_link_character_rabbit;
  global.link_character_spr[LINK_CHARACTER.WOLF] = spr_link_character_wolf;
  global.link_character_spr[LINK_CHARACTER.MOUSE] = spr_link_character_mouse;

  global.link_character_pal[LINK_CHARACTER.LINK] = (global.xmas ? spr_palette_link_xmas : spr_palette_link);
  global.link_character_pal[LINK_CHARACTER.GIRL] = spr_palette_girl;
  global.link_character_pal[LINK_CHARACTER.MONKEY] = spr_palette_monkey;
  global.link_character_pal[LINK_CHARACTER.FROG] = spr_palette_frog;
  global.link_character_pal[LINK_CHARACTER.FOX] = spr_palette_fox;
  global.link_character_pal[LINK_CHARACTER.PENGUIN] = spr_palette_penguin;
  global.link_character_pal[LINK_CHARACTER.RABBIT] = spr_palette_rabbit;
  global.link_character_pal[LINK_CHARACTER.WOLF] = spr_palette_wolf;
  global.link_character_pal[LINK_CHARACTER.MOUSE] = spr_palette_mouse;

  var _file;
  for (var i = 0; i < 9; i++) {
    var _chr_dir = GAME_DIR_DATA + "Characters\\" + string(i + 1);

    if (directory_exists(_chr_dir)) {
      _file = file_find_first(_chr_dir + "\\*.png", fa_none);
      file_find_close();

      if (_file == "<null>" || _file == "") {
        continue;
      } else {
        global.link_character_spr[i] = sprite_add(_chr_dir + "\\" + _file, 1, false, false, 0, 0);
        global.link_character_pal[i] = noone;
      }

      var _pal_dir = _chr_dir + "\\Pal";

      if (directory_exists(_pal_dir)) {
        _file = file_find_first(_pal_dir + "\\*.png", fa_none);
        file_find_close();

        if (_file == "<null>" || _file == "") {
          continue;
        } else {
          global.link_character_pal[i] = sprite_add(_pal_dir + "\\" + _file, 1, false, false, 0, 0);
        }
      }
    }
  }
}

/// @function link_sprites_destroy()
/// @desc Deletes the sprites made by link_sprites_construct.
function link_sprites_destroy() {
  sprite_delete(global.link_spr_stand_down);
  sprite_delete(global.link_spr_stand_up);
  sprite_delete(global.link_spr_stand_right);
  sprite_delete(global.link_spr_stand_left);

  sprite_delete(global.link_spr_walk_down);
  sprite_delete(global.link_spr_walk_up);
  sprite_delete(global.link_spr_walk_right);
  sprite_delete(global.link_spr_walk_left);

  sprite_delete(global.link_spr_push_down);
  sprite_delete(global.link_spr_push_up);
  sprite_delete(global.link_spr_push_right);
  sprite_delete(global.link_spr_push_left);

  sprite_delete(global.link_spr_carrying_down);
  sprite_delete(global.link_spr_carrying_up);
  sprite_delete(global.link_spr_carrying_right);
  sprite_delete(global.link_spr_carrying_left);

  sprite_delete(global.link_spr_throwing_down);
  sprite_delete(global.link_spr_throwing_up);
  sprite_delete(global.link_spr_throwing_right);
  sprite_delete(global.link_spr_throwing_left);

  sprite_delete(global.link_spr_pick_up_down);
  sprite_delete(global.link_spr_pick_up_up);
  sprite_delete(global.link_spr_pick_up_right);
  sprite_delete(global.link_spr_pick_up_left);

  sprite_delete(global.link_spr_sword_down);
  sprite_delete(global.link_spr_sword_up);
  sprite_delete(global.link_spr_sword_right);
  sprite_delete(global.link_spr_sword_left);

  sprite_delete(global.link_spr_sword_poke_down);
  sprite_delete(global.link_spr_sword_poke_up);
  sprite_delete(global.link_spr_sword_poke_right);
  sprite_delete(global.link_spr_sword_poke_left);

  sprite_delete(global.link_spr_boomerang_down);
  sprite_delete(global.link_spr_boomerang_up);
  sprite_delete(global.link_spr_boomerang_right);
  sprite_delete(global.link_spr_boomerang_left);

  sprite_delete(global.link_spr_hookshot_down);
  sprite_delete(global.link_spr_hookshot_up);
  sprite_delete(global.link_spr_hookshot_right);
  sprite_delete(global.link_spr_hookshot_left);

  sprite_delete(global.link_spr_bow_down);
  sprite_delete(global.link_spr_bow_up);
  sprite_delete(global.link_spr_bow_right);
  sprite_delete(global.link_spr_bow_left);

  sprite_delete(global.link_spr_rod_down);
  sprite_delete(global.link_spr_rod_up);
  sprite_delete(global.link_spr_rod_right);
  sprite_delete(global.link_spr_rod_left);

  sprite_delete(global.link_spr_powder_down);
  sprite_delete(global.link_spr_powder_up);
  sprite_delete(global.link_spr_powder_right);
  sprite_delete(global.link_spr_powder_left);

  sprite_delete(global.link_spr_hurt_down);
  sprite_delete(global.link_spr_hurt_up);
  sprite_delete(global.link_spr_hurt_right);
  sprite_delete(global.link_spr_hurt_left);

  sprite_delete(global.link_spr_holding_item);
  sprite_delete(global.link_spr_holding_item2);

  sprite_delete(global.link_spr_dead);

  sprite_delete(global.link_spr_falling);

  sprite_delete(global.link_spr_shock);

  sprite_delete(global.link_spr_star);

  sprite_delete(global.link_spr_stand_sword_charge_down);
  sprite_delete(global.link_spr_stand_sword_charge_up);
  sprite_delete(global.link_spr_stand_sword_charge_right);
  sprite_delete(global.link_spr_stand_sword_charge_left);

  sprite_delete(global.link_spr_walk_sword_charge_down);
  sprite_delete(global.link_spr_walk_sword_charge_up);
  sprite_delete(global.link_spr_walk_sword_charge_right);
  sprite_delete(global.link_spr_walk_sword_charge_left);

  sprite_delete(global.link_spr_sword_spin_down);
  sprite_delete(global.link_spr_sword_spin_up);
  sprite_delete(global.link_spr_sword_spin_right);
  sprite_delete(global.link_spr_sword_spin_left);

  sprite_delete(global.link_spr_descending_top1);
  sprite_delete(global.link_spr_descending_top2);
  sprite_delete(global.link_spr_descending_bottom1);
  sprite_delete(global.link_spr_descending_bottom2);

  sprite_delete(global.link_spr_dungeon_icon);
  sprite_delete(global.link_spr_map_icon);
}
