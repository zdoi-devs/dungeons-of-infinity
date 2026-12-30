/// @description obj_hud Draw Event

if (global.level.Index == DUNGEON_LEVEL.START) {
  main_alpha = 1 - obj_intro.dark_screen_alpha;
}

draw_set_color(c_white);
draw_set_alpha(main_alpha);

if (show_level_name) {
  draw_set_halign(fa_center);
  draw_set_font(global.font_blue);
  draw_set_alpha(show_level_name_alpha);
  draw_text(obj_camera.X + 128, obj_camera.Y + 100, text_get(global.dungeon_names[global.level.Index]));
  draw_set_alpha(1);
}

draw_set_halign(fa_left);
draw_set_font(global.font_numbers);

if (!global.users[global.user_index].Prefs[PREF.HUD])
  exit;

draw_sprite_ext(spr_hud_life, 0, main_side + 15, 3, 1, 1, 0, health_low_pulse_color, 1);

// Draw empty containers first
var _heart_index;
for (_heart_index = 0; _heart_index < global.inventory.ItemData[ITEM_CLASS.HEART_PIECE].Amount; _heart_index++) {
  draw_sprite_ext(spr_hud_heart, 0, hearts_x[_heart_index], hearts_y[_heart_index], 1, 1, 0, health_low_pulse_color, 1);
}

var _health_to_draw = max(LINK_HEALTH - add_health, 0);

// Full hearts
var _full_hearts = floor(_health_to_draw);
for (_heart_index = 0; _heart_index < _full_hearts; _heart_index++) {
  draw_sprite_ext(spr_hud_heart, 4, hearts_x[_heart_index], hearts_y[_heart_index], 1, 1, 0, health_low_pulse_color, 1);
}

// Last heart piece
_health_to_draw -= _full_hearts;
if (_health_to_draw > 0) {
  var _heart_value = (_health_to_draw < 0.25 ? 1 : clamp(floor(_health_to_draw * 4), 0, 3));
  draw_sprite_ext(spr_hud_heart, _heart_value, hearts_x[_heart_index], hearts_y[_heart_index], 1, 1, 0, health_low_pulse_color, 1);
}

// Magic Meter

draw_sprite(spr_hud_magic, 0, main_side + 2, 31);
draw_sprite_stretched(spr_hud_magic_meter_liquid, 0, mmx, mmy, magic_w, 6);

// Items

draw_sprite(spr_hud_items, 0, main_side + 4, 52);

hud_draw_equipped_item();

draw_set_font(global.font_numbers);

// Keys
if (global.inventory.ItemData[ITEM_CLASS.MASTER_KEY].Owns[0])
  draw_sprite(spr_hud_infinite, 0, keys_x, keys_y + 1);
else
  draw_text(keys_x, keys_y, string(global.inventory.ItemData[ITEM_CLASS.KEY].Amount));

// Rupees
draw_text(rupees_x, rupees_y, rupees_str);

// Attack / Defense
draw_set_color(attack_color);
draw_text(obj_hud.attack_x, obj_hud.attack_y, string(obj_link.attack_points));
draw_set_color(defense_color);
draw_text(obj_hud.defense_x, obj_hud.defense_y, string(obj_link.defense_points));

// Arrows
draw_set_color(arrows_color);
draw_text(arrows_x, arrows_y, score_text(global.inventory.ItemData[ITEM_CLASS.ARROWS].Amount[0], 2));

// Bombs
draw_set_color(bombs_color);
draw_text(bombs_x, bombs_y, score_text(global.inventory.ItemData[ITEM_CLASS.BOMBS].Amount[0], 2));

draw_set_color(c_white);

draw_sprite(spr_hud_side1, 0, main_side + 3, 92);
if (global.speedrun) {
  draw_sprite(spr_hud_side2_alt, 0, map_side + 2, 2);
} else {
  draw_sprite(spr_hud_side2, 0, map_side + 2, 2);
}

// 1st row

// Sword
draw_sprite(spr_hud_sword, global.inventory.ItemData[ITEM_CLASS.SWORD].Index + 1, sword_x, sword_y);

// Tunic
draw_sprite(spr_hud_tunic, max(global.inventory.ItemData[ITEM_CLASS.TUNIC].Index, 0), tunic_x, tunic_y);

// Shield
draw_sprite(spr_hud_shield, global.inventory.ItemData[ITEM_CLASS.SHIELD].Index + 1, shield_x, shield_y);

// 2nd row

// Map
draw_sprite(spr_hud_map, draw_map ? 1 : 0, map_item_x, map_item_y);

// Compass
draw_sprite(spr_hud_compass, draw_compass ? 1 : 0, compass_x, compass_y);

// Gloves
draw_sprite(spr_hud_gloves, global.inventory.ItemData[ITEM_CLASS.GLOVES].Index + 1, gloves_x, gloves_y);

// 3rd row

// Moon Pearl
draw_sprite(spr_hud_moon_pearl, global.inventory.ItemData[ITEM_CLASS.MOON_PEARL].Owns[0] ? (global.level.switch_block_active_color + 1) : 0, moon_pearl_x, moon_pearl_y);

// Master Key
draw_sprite(spr_hud_master_key, global.inventory.ItemData[ITEM_CLASS.MASTER_KEY].Owns[0] ? 1 : 0, master_key_x, master_key_y);

// Lamp
draw_sprite(spr_hud_lamp, global.inventory.ItemData[ITEM_CLASS.LAMP].Index + 1, lamp_x, lamp_y);

// Pendents
for (var i = 0; i < PENDANT_COUNT; i++)
  draw_sprite((global.inventory.ItemData[ITEM_CLASS.PENDANT].Owns[i] ? spr_hud_pendents : spr_hud_pendents_grey), i, obj_hud.pendants_x[i], obj_hud.pendants_y[i]);

// Store/precompute speedrun data
if (global.link_dead == true) {
  ingame_time = ingame_time_storage;
} else {
  ingame_time = time_playing_total();
  ingame_time_storage = ingame_time;
}
if (global.game_beaten) {
  ingame_time = global.time_playing_total_end;
}
run_splits = global.current_splits;
current_splits_length = array_length(run_splits);
run_personal_best = global.personal_best_splits;
run_best_segments = global.best_segment_times;
// Crystals
if (!global.speedrun) {
  for (var i = 0; i < 3; i++) {
    draw_sprite(spr_hud_crystal, show_crystals && i <= obj_hud.BossesDefeated - 1 ? 1 : 0, crystals_x[i], crystals_y);
  }
  // Speedrun Timer
} else {
  draw_set_font(global.menu_font_prop);
  draw_set_halign(fa_right);
  draw_text(timer_x, timer_y, time_str(ingame_time));
}
// Split Timers
draw_set_font(global.font_small);
draw_set_halign(fa_right);
hud_draw_speedrun();
hud_draw_dungeon_icons();
hud_draw_small_map();

draw_set_alpha(1);

with (obj_aghanim_end) {
  if (exiting) {
    draw_set_alpha(exit_fade);
    draw_set_color(0);
    draw_rectangle(obj_hud.hud_left, 0, 0, CAM_H, false);
  }

  draw_set_alpha(1);
  draw_set_color(#FFFFFF);
}

if (global.speedrun && (surface_exists(pix_surf))) {
  draw_surface_ext(pix_surf, main_side + 3, 158, 2, 3, 0, c_white, 1);
}
