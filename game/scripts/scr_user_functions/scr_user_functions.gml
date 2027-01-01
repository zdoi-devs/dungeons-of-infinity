/// @function user_create()
/// @desc A user slot: name, preferences, stats, cheats, saved game and controls.
/// @constructor
function user_create() constructor {
  Name = "";

  Prefs = user_default_pref();

  Stats = array_create(global.stat_count);

  Cheats = {};
  init_cheats_struct(self);

  SaveData = -1;

  DungeonSeq = array_create(DUNGEON_CLASSES - 1);
  DungeonSeqIndex = array_create(DUNGEON_CLASSES - 1);

  InputProfile_Gamepad = input_profile_export("gamepad",, false);
  InputProfile_Keyboard = input_profile_export("keyboard",, false);

  UsedFortuneTellerReadings = [];
  UsedCatacombGraveHeadings = [];
}

/// @function user_verify_integrity()
/// @desc Checks the user data and adds fields that older versions did not have.
/// @return {Real} 0 if everything is fine, otherwise an error code
function user_verify_integrity() {
  // Preferences may change with updates. This function checks to see if there's fields missing then updates them

  var _error_code = 0;

  var _user = global.users[global.user_index];

  if (!variable_struct_exists(_user, "Name"))
    variable_struct_set(_user, "Name", "");

  if (!input_profile_verify(global.users[global.user_index].InputProfile_Keyboard, "keyboard")) {
    global.users[global.user_index].InputProfile_Keyboard = input_profile_export("keyboard",, false);
    _error_code = 1;
  }
  if (!input_profile_verify(global.users[global.user_index].InputProfile_Gamepad, "gamepad")) {
    global.users[global.user_index].InputProfile_Gamepad = input_profile_export("gamepad",, false);
    _error_code = 2;
  }

  if (variable_struct_exists(_user, "Prefs")) {
    var _prefs = array_length(_user.Prefs);
    if (_prefs < global.pref_count) {
      for (var i = 0; i < global.pref_count - _prefs; i++) {
        array_push(_user.Prefs, false);
      }
    }
  } else {
    variable_struct_set(_user, "Prefs", user_default_pref());
  }

  if (variable_struct_exists(_user, "Stats")) {
    var _stats = array_length(_user.Stats);
    if (_stats < global.stat_count) {
      for (var i = 0; i < global.stat_count - _stats; i++) {
        array_push(_user.Stats, 0);
      }
    }
  } else {
    variable_struct_set(_user, "Stats", array_create(global.stat_count));
  }
  // Runs that were continued from a save could store an incomplete personal best
  if (is_array(_user.Stats[STAT.PERSONAL_BEST_SPLITS]) && array_length(_user.Stats[STAT.PERSONAL_BEST_SPLITS]) != SPLIT_COUNT) {
    _user.Stats[STAT.PERSONAL_BEST_SPLITS] = 0;
  }
  if (!is_array(_user.Stats[STAT.BEST_SEGMENTS]) || array_length(_user.Stats[STAT.BEST_SEGMENTS]) < SPLIT_COUNT) {
    if (_user.Stats[STAT.BEST_SEGMENTS] == 0) {
      _user.Stats[STAT.BEST_SEGMENTS] = array_create(SPLIT_COUNT, 0);
    } else if (is_array(_user.Stats[STAT.BEST_SEGMENTS])) {
      array_resize(_user.Stats[STAT.BEST_SEGMENTS], SPLIT_COUNT);
    }
  }
  // Append personal best splits to best times if there is a personal best but no best times
  if (array_length(_user.Stats[STAT.PERSONAL_BEST_SPLITS]) == SPLIT_COUNT) {
    for (var i = 0; i < SPLIT_COUNT; i++) {
      if (_user.Stats[STAT.BEST_SEGMENTS][i] == 0) {
        if (i == 0) {
          _user.Stats[STAT.BEST_SEGMENTS][0] = _user.Stats[STAT.PERSONAL_BEST_SPLITS][0];
        } else {
          _user.Stats[STAT.BEST_SEGMENTS][i] = _user.Stats[STAT.PERSONAL_BEST_SPLITS][i] - _user.Stats[STAT.PERSONAL_BEST_SPLITS][i - 1];
        }
      }
    }
  }

  if (variable_struct_exists(_user, "SaveData")) {
    if (is_struct(_user.SaveData)) {
      if (!variable_struct_exists(_user.SaveData, "Level"))
        variable_struct_set(_user.SaveData, "Level", 0);

      if (!variable_struct_exists(_user.SaveData, "LinkCharacterIndex"))
        variable_struct_set(_user.SaveData, "LinkCharacterIndex", 0);

      if (!variable_struct_exists(_user.SaveData, "ItemData"))
        variable_struct_set(_user.SaveData, "ItemData", 0);

      if (!variable_struct_exists(_user.SaveData, "Inventory"))
        variable_struct_set(_user.SaveData, "Inventory", 0);

      if (!variable_struct_exists(_user.SaveData, "ChallengeOptions"))
        variable_struct_set(_user.SaveData, "ChallengeOptions", 0);
      if (!variable_struct_exists(_user.SaveData, "Challenges"))
        variable_struct_set(_user.SaveData, "Challenges", 0);

      if (!variable_struct_exists(_user.SaveData, "Cursed"))
        variable_struct_set(_user.SaveData, "Cursed", false);
      if (!variable_struct_exists(_user.SaveData, "CurseEffect"))
        variable_struct_set(_user.SaveData, "CurseEffect", 0);
      if (!variable_struct_exists(_user.SaveData, "CurseEffectStr"))
        variable_struct_set(_user.SaveData, "CurseEffectStr", "");
      if (!variable_struct_exists(_user.SaveData, "CurseTask"))
        variable_struct_set(_user.SaveData, "CurseTask", 0);
      if (!variable_struct_exists(_user.SaveData, "CurseTaskStr"))
        variable_struct_set(_user.SaveData, "CurseTaskStr", "");
      if (!variable_struct_exists(_user.SaveData, "CurseTaskItem"))
        variable_struct_set(_user.SaveData, "CurseTaskItem", -1);
      if (!variable_struct_exists(_user.SaveData, "CurseTaskCount"))
        variable_struct_set(_user.SaveData, "CurseTaskCount", 0);
      if (!variable_struct_exists(_user.SaveData, "CurseLastEffect"))
        variable_struct_set(_user.SaveData, "CurseLastEffect", 0);
      if (!variable_struct_exists(_user.SaveData, "CurseLastTask"))
        variable_struct_set(_user.SaveData, "CurseLastTask", 0);
      if (!variable_struct_exists(_user.SaveData, "CurseLastTaskItem"))
        variable_struct_set(_user.SaveData, "CurseLastTaskItem", 0);
      if (!variable_struct_exists(_user.SaveData, "CurseHealthDrainAlarm"))
        variable_struct_set(_user.SaveData, "CurseHealthDrainAlarm", -1);

      if (!variable_struct_exists(_user.SaveData, "BossesDefeated"))
        variable_struct_set(_user.SaveData, "BossesDefeated", 0);

      if (!variable_struct_exists(_user.SaveData, "TimePlayed"))
        variable_struct_set(_user.SaveData, "TimePlayed", 0);

      // The splits of older saves are unknown, which is stored as 0. The level of the save is not finished yet.
      if (!variable_struct_exists(_user.SaveData, "CurrentSplits"))
        variable_struct_set(_user.SaveData, "CurrentSplits", array_create(max(_user.SaveData.Level - 1, 0), 0));

      if (!variable_struct_exists(_user.SaveData, "Swordless"))
        variable_struct_set(_user.SaveData, "Swordless", 0);

      if (!variable_struct_exists(_user.SaveData, "BonusItem"))
        variable_struct_set(_user.SaveData, "BonusItem", 0);

      if (!variable_struct_exists(_user.SaveData, "GameVersion"))
        variable_struct_set(_user.SaveData, "GameVersion", "");
    }
  } else {
    variable_struct_set(_user, "SaveData", -1);
  }

  if (!variable_struct_exists(_user, "DungeonSeq"))
    variable_struct_set(_user, "DungeonSeq", array_create(DUNGEON_CLASSES - 1));
  if (!variable_struct_exists(_user, "DungeonSeqIndex"))
    variable_struct_set(_user, "DungeonSeqIndex", array_create(DUNGEON_CLASSES - 1));

  if (!variable_struct_exists(_user, "InputProfile_Gamepad"))
    variable_struct_set(_user, "InputProfile_Gamepad", input_profile_export("gamepad",, false));
  if (!variable_struct_exists(_user, "InputProfile_Keyboard"))
    variable_struct_set(_user, "InputProfile_Keyboard", input_profile_export("keyboard",, false));

  if (!variable_struct_exists(_user, "UsedFortuneTellerReadings"))
    variable_struct_set(_user, "UsedFortuneTellerReadings", []);
  if (!variable_struct_exists(_user, "UsedCatacombGraveHeadings"))
    variable_struct_set(_user, "UsedCatacombGraveHeadings", []);

  // Cheats initialization
  init_cheats_struct(_user);

  user_save();

  return _error_code;
}

/// @function user_save_data_struct()
/// @desc The saved game of a user.
/// @constructor
function user_save_data_struct() constructor {
  Level = 0;

  LinkCharacterIndex = 0;

  ItemData = 0;

  Inventory = 0;

  ChallengeOptions = 0;
  self.Challenges = 0; // "self." needed: name clashes with enum Challenges

  Cursed = false;
  CurseEffect = 0;
  CurseEffectStr = "";
  CurseTask = 0;
  CurseTaskStr = "";
  CurseTaskItem = -1;
  CurseTaskCount = 0;
  CurseLastEffect = -1;
  CurseLastTask = -1;
  CurseLastTaskItem = -1;
  CurseHealthDrainAlarm = -1;

  BossesDefeated = 0;

  TimePlayed = 0;

  CurrentSplits = [];

  Swordless = false;

  BonusItem = STARTING_GEAR.NONE;

  GameVersion = "";
}

/// @function user_save_game()
/// @desc Stores the current run in the user's saved game.
function user_save_game() {
  if (global.users[global.user_index].SaveData != -1) {
    delete global.users[global.user_index].SaveData;
  }

  global.users[global.user_index].SaveData = new user_save_data_struct();

  global.users[global.user_index].SaveData.Level = global.level.Index;

  global.users[global.user_index].SaveData.LinkCharacterIndex = global.link_character_index;

  global.users[global.user_index].SaveData.ItemData = struct_copy(global.item_data);

  global.users[global.user_index].SaveData.Inventory = struct_copy(global.inventory);

  global.users[global.user_index].SaveData.ChallengeOptions = struct_copy(global.challenge_options);
  global.users[global.user_index].SaveData.Challenges = struct_copy(global.challenges);

  global.users[global.user_index].SaveData.Cursed = global.cursed;
  global.users[global.user_index].SaveData.CurseEffect = global.curse_effect;
  global.users[global.user_index].SaveData.CurseEffectStr = global.curse_effect_str;
  global.users[global.user_index].SaveData.CurseTask = global.curse_task;
  global.users[global.user_index].SaveData.CurseTaskStr = global.curse_task_str;
  global.users[global.user_index].SaveData.CurseTaskItem = global.curse_task_item;
  global.users[global.user_index].SaveData.CurseTaskCount = global.curse_task_count;
  global.users[global.user_index].SaveData.CurseLastEffect = global.curse_last_effect;
  global.users[global.user_index].SaveData.CurseLastTask = global.curse_last_task;
  global.users[global.user_index].SaveData.CurseLastTaskItem = global.curse_last_task_item;
  global.users[global.user_index].SaveData.CurseHealthDrainAlarm = obj_link.alarm[3];

  global.users[global.user_index].SaveData.BossesDefeated = obj_hud.BossesDefeated;

  global.users[global.user_index].SaveData.TimePlayed = time_playing_total();

  global.users[global.user_index].SaveData.CurrentSplits = struct_copy(global.current_splits);

  global.users[global.user_index].SaveData.Swordless = global.swordless;

  global.users[global.user_index].SaveData.BonusItem = global.starting_gear;

  global.users[global.user_index].SaveData.GameVersion = VERSION;

  user_update_stats();

  user_save();
}

/// @function user_del_save_data()
/// @desc Deletes the user's saved game.
function user_del_save_data() {
  delete global.users[global.user_index].SaveData;
  global.users[global.user_index].SaveData = -1;
}

/// @function user_default_pref()
/// @desc Returns the default preferences, in the order of the PREF enum.
/// @return {Array} The preferences
function user_default_pref() {
  return [true, true, true, false, true, false, false, false];
}

/// @function user_save()
/// @desc Writes all users to disk, through a temporary file so a crash cannot corrupt the save.
function user_save() {
  var _buffer = encode_data_to_buffer(global.users);

  if (file_exists("Users_Temp")) {
    file_delete("Users_Temp");
  }

  if (file_exists(USERS_FILE)) {
    file_copy(USERS_FILE, "Users_Temp");

    var _file_saved = xzip_write("Users_Temp", _buffer, XZIP_FILE_USERS);

    if (_file_saved) {
      file_delete(USERS_FILE);
      file_rename("Users_Temp", USERS_FILE);
    } else {
      file_delete("Users_Temp");
    }
  }

  buffer_delete(_buffer);
}

/// @function user_load_personal_best()
/// @desc Loads the user's best times for the speedrun timer.
function user_load_personal_best() {
  var _user_stats = global.users[global.user_index].Stats;
  if (_user_stats[STAT.BEST_TIME] == 0) {
    global.personal_best_splits = 0;
  } else {
    global.personal_best_splits = _user_stats[STAT.PERSONAL_BEST_SPLITS];
  }
  global.best_segment_times = _user_stats[STAT.BEST_SEGMENTS];
}

/// @function user_update_stats()
/// @desc Adds the stats of this session to the user's stats.
function user_update_stats() {
  var _user_stats = global.users[global.user_index].Stats;

  _user_stats[STAT.GAMES_PLAYED] += global.stats_to_add[STAT.GAMES_PLAYED];
  _user_stats[STAT.GAMES_WON] += global.stats_to_add[STAT.GAMES_WON];
  _user_stats[STAT.DEATHS] += global.stats_to_add[STAT.DEATHS];
  _user_stats[STAT.MONSTERS] += global.stats_to_add[STAT.MONSTERS];
  _user_stats[STAT.RUPEES] += global.stats_to_add[STAT.RUPEES];
  _user_stats[STAT.TREASURES] += global.stats_to_add[STAT.TREASURES];

  if (global.time_playing_total_end != 0) {
    if (_user_stats[STAT.BEST_TIME] == 0 || global.time_playing_total_end < _user_stats[STAT.BEST_TIME]) {
      _user_stats[STAT.BEST_TIME] = global.time_playing_total_end;
    }
    // Runs with unknown splits can't be compared, see user_verify_integrity
    if (array_length(global.current_splits) == SPLIT_COUNT && !array_contains(global.current_splits, 0)) {
      if (_user_stats[STAT.PERSONAL_BEST_SPLITS] == 0) {
        _user_stats[STAT.PERSONAL_BEST_SPLITS] = global.current_splits;
      } else if (global.current_splits[SPLIT_COUNT - 1] < _user_stats[STAT.PERSONAL_BEST_SPLITS][SPLIT_COUNT - 1]) {
        _user_stats[STAT.PERSONAL_BEST_SPLITS] = global.current_splits;
      }
    }
  }

  for (var i = 0; i < array_length(global.current_splits); i++) {
    // Skip segments that start or end at an unknown split
    if (global.current_splits[i] == 0 || (i > 0 && global.current_splits[i - 1] == 0)) {
      continue;
    }

    var _current_segment_time = (i == 0) ? global.current_splits[i] : (global.current_splits[i] - global.current_splits[i - 1]);
    if (_user_stats[STAT.BEST_SEGMENTS][i] > _current_segment_time || _user_stats[STAT.BEST_SEGMENTS][i] == 0) {
      _user_stats[STAT.BEST_SEGMENTS][i] = _current_segment_time;
    }
  }

  global.stats_to_add = 0;
  global.stats_to_add = array_create(global.stat_count);
}

/// @function user_save_stats()
/// @desc Updates the user's stats and saves them.
function user_save_stats() {
  user_update_stats();

  user_save();
}

/// @function user_save_controls()
/// @desc Saves the user's controls.
function user_save_controls() {
  global.users[global.user_index].InputProfile_Gamepad = input_profile_export("gamepad",, false);
  global.users[global.user_index].InputProfile_Keyboard = input_profile_export("keyboard",, false);

  user_save();
}

/// @function user_delete()
/// @desc Deletes the current user and leaves an empty slot.
function user_delete() {
  array_delete(global.users, global.user_index, 1);
  array_insert(global.users, global.user_index, new user_create());
  user_save();
}

/// @function settings_save_ini()
/// @desc Writes the settings to options.ini in the save folder, not next to the game.
function settings_save_ini() {
  try {
    ini_open("options.ini");
    ini_write_real("Screen", "Fullscreen", global.fullscreen ? 1 : 0);
    ini_write_real("Audio", "MusicVol", round(global.music_vol * 100) / 100);
    ini_write_real("Audio", "SFXVol", round(global.sfx_vol * 100) / 100);
    ini_write_real("Audio", "SFXCutsBGM", global.sfx_cuts_bgm ? 1 : 0);
    ini_write_real("Preferences", "Gore", global.gore ? 1 : 0);
    ini_write_real("Preferences", "Lighting", global.global_lighting ? 1 : 0);
    ini_write_real("Preferences", "Speedrun", global.speedrun ? 1 : 0);
    ini_write_real("Preferences", "HoverEquip", global.hover_equip ? 1 : 0);
    ini_write_real("Preferences", "AltTabPause", global.alt_tab_pause ? 1 : 0);
    ini_write_real("Preferences", "StairPause", global.stair_pause ? 1 : 0);
    ini_write_real("Preferences", "PegasusBoots", global.pegasus_boots ? 1 : 0);
    ini_write_real("Preferences", "SwordPoke", global.sword_poke ? 1 : 0);
    ini_write_real("Preferences", "ALttPLanmolas", global.alttp_lanmolas ? 1 : 0);
    ini_write_real("Preferences", "ALttPMoldorm", global.alttp_moldorm ? 1 : 0);
    ini_write_real("Preferences", "ALttPMiniMoldorms", global.alttp_mini_moldorms ? 1 : 0);
    ini_write_real("Preferences", "ALttPBeamos", global.alttp_beamos ? 1 : 0);
    ini_write_real("Preferences", "ALttPBubbles", global.alttp_bubbles ? 1 : 0);
    ini_write_real("Preferences", "ALttPKeese", global.alttp_keese ? 1 : 0);
    ini_write_real("Preferences", "ALttPBaris", global.alttp_baris ? 1 : 0);
    ini_write_real("Preferences", "ALttPHelmasaurs", global.alttp_helmasaurs ? 1 : 0);
    ini_write_real("Preferences", "ALttPHardhatBeetles", global.alttp_hardhat_beetles ? 1 : 0);
    ini_write_real("Preferences", "ALttPHoarders", global.alttp_hoarders ? 1 : 0);
    ini_write_real("Preferences", "ALttPGuruBars", global.alttp_guru_bars ? 1 : 0);
    ini_write_real("Preferences", "ALttPBoomerang", global.alttp_boomerang ? 1 : 0);
    ini_write_real("Preferences", "ALttPHookshot", global.alttp_hookshot ? 1 : 0);
    ini_write_real("Preferences", "HookshotPull", global.hookshot_pull ? 1 : 0);
    ini_write_real("Preferences", "SaveVersionCheck", global.save_version_check ? 1 : 0);
    ini_write_real("Preferences", "CanSkipTitle", global.can_skip_title ? 1 : 0);
    ini_write_real("Controls", "AnalogueThreshold", round(global.gamepad_analogue_threshold * 100) / 100);
    ini_close();
  } catch (_e) {
    show_debug_message("Settings_SaveIni failed: " + string(_e.message));
  }
}
