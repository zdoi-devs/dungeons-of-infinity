ingame_time_storage = 0
MainAlpha = 1;
EndingAlpha = 0;

HUD_Left = -400;
HUD_Right = -72;


AddHealth = 0;
AddHealthSoundCounter = 0;
AddMagic = 0;
AddMagicSoundCounter = 0;
AddRupees = 0;
AddRupeesCount = 0;

HealthLowPulse = 0;
HealthLowPulseDir = 0;
HealthLowPulseColor = #FFFFFF;
RupeesStr = ""

BossesDefeated = 0;
ShowCrystals = true;

ShowLevelName = false;
ShowLevelName_Alpha = -3; //-3 to give a pause until it starts showing up. Easier than adding an alarm
ShowLevelName_FadeDir = 1;
ShowLevelName_Pause = false;

CheckPendentSecret = false;

HUD_SetPositions(LEFT);

var _paths = [
    working_directory + "data.win",
    working_directory + "data/data_d",
    working_directory + "data/data_r",
    parameter_string(0)               
];
if global.Speedrun{
	pixel_count = 16;
	global.file_hash = hash_files(_paths);                 
	pix_buf  = buffer_create(pixel_count * 4, buffer_fixed, 1);
	pix_surf = surface_create(1, pixel_count);
	file_hash = hash_files_and_log(_paths, "hashes.txt");
	show_debug_message(game_save_id);
}