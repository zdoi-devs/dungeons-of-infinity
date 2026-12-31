/// @description obj_hud Draw Event

if (global.level.Index == DUNGEON_LEVEL.START) {
  main_alpha = 1 - obj_intro.dark_screen_alpha;
}

draw_set_color(c_white);
draw_set_alpha(main_alpha);

if (show_level_name)
  hud_draw_level_name();

draw_set_halign(fa_left);
draw_set_font(global.font_numbers);

if (!global.users[global.user_index].Prefs[PREF.HUD])
  exit;

// Main side
hud_draw_hearts();

draw_sprite(spr_hud_magic, 0, main_side + 2, 31);
draw_sprite_stretched(spr_hud_magic_meter_liquid, 0, mmx, mmy, magic_w, 6);

draw_sprite(spr_hud_items, 0, main_side + 4, 52);
hud_draw_equipped_item();
hud_draw_numbers();

// Frames of the lower main side and of the map side
draw_sprite(spr_hud_side1, 0, main_side + 3, 92);
draw_sprite(global.speedrun ? spr_hud_side2_alt : spr_hud_side2, 0, map_side + 2, 2);

hud_draw_equipment();

// Crystals, or the timer of a speedrun in their place
hud_update_speedrun_times();
if (!global.speedrun) {
  for (var i = 0; i < 3; i++)
    draw_sprite(spr_hud_crystal, show_crystals && i < BossesDefeated ? 1 : 0, crystals_x[i], crystals_y);
} else {
  draw_set_font(global.menu_font_prop);
  draw_set_halign(fa_right);
  draw_text(timer_x, timer_y, time_str(ingame_time));
}

// Map side
draw_set_font(global.font_small);
draw_set_halign(fa_right);
hud_draw_speedrun();
hud_draw_dungeon_icons();
hud_draw_small_map();

draw_set_alpha(1);

hud_draw_ending_fade();

// The hash of the game files and Link's hearts, shown as a column of colored pixels
if (global.speedrun && surface_exists(pix_surf))
  draw_surface_ext(pix_surf, main_side + 3, 158, 2, 3, 0, c_white, 1);
