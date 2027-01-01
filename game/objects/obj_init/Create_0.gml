/// @description obj_init Create Event - First object of the game: prepares the window and loads all data

global.font_blue = font_add_sprite(spr_font_blue, ord(" "), true, 0);
global.font_small = font_add_sprite_ext(spr_font_small, " .,!?':;-+*=<>()[]\\/_0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ", true, 1);
global.font_small_light_red = font_add_sprite_ext(spr_font_small_light_red, " .,!?':;-+*=<>()[]\\/_0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ", true, 1);
global.font_small_dark_red = font_add_sprite_ext(spr_font_small_dark_red, " .,!?':;-+*=<>()[]\\/_0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ", true, 1);
global.font_small_light_green = font_add_sprite_ext(spr_font_small_light_green, " .,!?':;-+*=<>()[]\\/_0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ", true, 1);
global.font_small_dark_green = font_add_sprite_ext(spr_font_small_dark_green, " .,!?':;-+*=<>()[]\\/_0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ", true, 1);
global.font_small_gold = font_add_sprite_ext(spr_font_small_gold, " .,!?':;-+*=<>()[]\\/_0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ", true, 1);
global.font_numbers = font_add_sprite_ext(spr_hud_numbers, "0123456789", false, 0);

var _date = date_current_datetime();
var _date_day = date_get_day(_date);
var _date_month = date_get_month(_date);

global.xmas = (_date_month == 12 && _date_day == 25);

// Whether the current run/main menu has cheats on.
global.cheats_enabled = false;

link_sprites_load();

ini_open("options.ini");

borderless = ini_read_real("Screen", "Borderless", false);
global.fullscreen = ini_read_real("Screen", "Fullscreen", 1) == 1 ? true : false;
global.music_vol = ini_read_real("Audio", "MusicVol", 0.7);
global.sfx_vol = ini_read_real("Audio", "SFXVol", 1.0);
global.sfx_cuts_bgm = ini_read_real("Audio", "SFXCutsBGM", 0) == 1 ? true : false;

global.gamepad_analogue_threshold = ini_read_real("Controls", "AnalogueThreshold", 0.4);

global.gore = ini_read_real("Preferences", "Gore", 1) == 1 ? true : false;
global.speedrun = ini_read_real("Preferences", "Speedrun", 0) == 1 ? true : false;
global.hover_equip = ini_read_real("Preferences", "HoverEquip", 0) == 1 ? true : false;
global.global_lighting = ini_read_real("Preferences", "Lighting", 1) == 1 ? true : false;
global.alt_tab_pause = ini_read_real("Preferences", "AltTabPause", 1) == 1 ? true : false;
global.save_version_check = ini_read_real("Preferences", "SaveVersionCheck", 1) == 1 ? true : false;
global.stair_pause = ini_read_real("Preferences", "StairPause", 1) == 1 ? true : false;
global.pegasus_boots = ini_read_real("Preferences", "PegasusBoots", 0) == 1 ? true : false;
global.sword_poke = ini_read_real("Preferences", "SwordPoke", 0) == 1 ? true : false;
global.alttp_lanmolas = ini_read_real("Preferences", "ALttPLanmolas", 0) == 1 ? true : false;
global.alttp_moldorm = ini_read_real("Preferences", "ALttPMoldorm", 0) == 1 ? true : false;
global.alttp_mini_moldorms = ini_read_real("Preferences", "ALttPMiniMoldorms", 0) == 1 ? true : false;
global.alttp_beamos = ini_read_real("Preferences", "ALttPBeamos", 0) == 1 ? true : false;
global.alttp_bubbles = ini_read_real("Preferences", "ALttPBubbles", 0) == 1 ? true : false;
global.alttp_keese = ini_read_real("Preferences", "ALttPKeese", 0) == 1 ? true : false;
global.alttp_baris = ini_read_real("Preferences", "ALttPBaris", 0) == 1 ? true : false;
global.alttp_helmasaurs = ini_read_real("Preferences", "ALttPHelmasaurs", 0) == 1 ? true : false;
global.alttp_hardhat_beetles = ini_read_real("Preferences", "ALttPHardhatBeetles", 0) == 1 ? true : false;
global.alttp_hoarders = ini_read_real("Preferences", "ALttPHoarders", 0) == 1 ? true : false;
global.alttp_guru_bars = ini_read_real("Preferences", "ALttPGuruBars", 0) == 1 ? true : false;
global.alttp_boomerang = ini_read_real("Preferences", "ALttPBoomerang", 0) == 1 ? true : false;
global.alttp_hookshot = ini_read_real("Preferences", "ALttPHookshot", 0) == 1 ? true : false;
global.hookshot_pull = ini_read_real("Preferences", "HookshotPull", 0) == 1 ? true : false;
global.can_skip_title = ini_read_real("Preferences", "CanSkipTitle", 1) == 1 ? true : false;
global.text_language = ini_read_string("Preferences", "Language", TEXT_LANGUAGE_DEFAULT);

ini_close();

text_init();
sound_spc_load();

draw = false;
init = false;

if (borderless) {
  window_set_fullscreen(false);
  alarm[0] = 10;
} else {
  // Init right away if no need to set up borderless
  draw = true;
  alarm[2] = 3;
}

audio_group_load(audiogroup_Music);
audio_group_load(audiogroup_SFX);
