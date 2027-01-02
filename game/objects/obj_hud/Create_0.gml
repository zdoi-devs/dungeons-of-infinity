/// @description obj_hud Create Event - Hearts, magic, rupees and the other parts of the HUD

ingame_time_storage = 0;
main_alpha = 1;
ending_alpha = 0;

hud_left = -400;
hud_right = -72;

add_health = 0;
add_health_sound_counter = 0;
add_magic = 0;
add_magic_sound_counter = 0;
add_rupees = 0;
add_rupees_count = 0;

health_low_pulse = 0;
health_low_pulse_dir = 0;
health_low_pulse_color = #FFFFFF;
low_health_beep_age = 0; // Frames since the last low health beep
rupees_str = "";

BossesDefeated = 0;
show_crystals = true;

show_level_name = false;
show_level_name_alpha = -3; //-3 to give a pause until it starts showing up. Easier than adding an alarm
show_level_name_fade_dir = 1;
show_level_name_pause = false;

check_pendent_secret = false;

hud_set_positions(DIR_LEFT);

// Use correct data folder
// If Linux: game.unx
// If Windows: data.win
var _data_file = (os_type == os_linux) ? "game.unx" : "data.win";
var _paths = [
  working_directory + _data_file,
  working_directory + "data/data_d",
  working_directory + "data/data_r",
  parameter_string(0)
];
if (global.speedrun) {
  pixel_count = 16;
  global.file_hash = hash_files(_paths);
  pix_buf = buffer_create(pixel_count * 4, buffer_fixed, 1);
  pix_surf = surface_create(1, pixel_count);
  file_hash = hash_files_and_log(_paths, "hashes.txt");
  show_debug_message(game_save_id);
}
