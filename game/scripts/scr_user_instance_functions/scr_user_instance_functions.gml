/// @function user_load_game()
/// @desc Restores the run in the user's saved game.
/// @self Id.Instance
function user_load_game() {
  global.continue_level = global.users[global.user_index].SaveData.Level;

  global.link_character_index = global.users[global.user_index].SaveData.LinkCharacterIndex;
  with (obj_link)
    link_load_character_index();

  global.item_data = struct_copy(global.users[global.user_index].SaveData.ItemData);

  global.inventory = struct_copy(global.users[global.user_index].SaveData.Inventory);

  global.starting_gear = global.users[global.user_index].SaveData.BonusItem;

  if (global.inventory.ItemData[ITEM_CLASS.ARROW_QUIVER].Owns[0])
    global.item_data[ITEM_CLASS.ARROWS].Type = ITEM_TYPE.PICKUP;

  global.challenge_options = struct_copy(global.users[global.user_index].SaveData.ChallengeOptions);
  global.challenges = struct_copy(global.users[global.user_index].SaveData.Challenges);

  global.cursed = global.users[global.user_index].SaveData.Cursed;
  global.curse_effect = global.users[global.user_index].SaveData.CurseEffect;
  global.curse_effect_str = global.users[global.user_index].SaveData.CurseEffectStr;
  global.curse_task = global.users[global.user_index].SaveData.CurseTask;
  global.curse_task_str = global.users[global.user_index].SaveData.CurseTaskStr;
  global.curse_task_item = global.users[global.user_index].SaveData.CurseTaskItem;
  global.curse_task_count = global.users[global.user_index].SaveData.CurseTaskCount;
  global.curse_last_effect = global.users[global.user_index].SaveData.CurseLastEffect;
  global.curse_last_task = global.users[global.user_index].SaveData.CurseLastTask;
  global.curse_last_task_item = global.users[global.user_index].SaveData.CurseLastTaskItem;
  if (curse_check(CURSE_EFFECTS.HEALTH_DRAIN))
    obj_link.alarm[3] = global.users[global.user_index].SaveData.CurseHealthDrainAlarm;

  obj_hud.BossesDefeated = global.users[global.user_index].SaveData.BossesDefeated;

  global.time_playing_total_saved = global.users[global.user_index].SaveData.TimePlayed;
  global.current_splits = struct_copy(global.users[global.user_index].SaveData.CurrentSplits);

  global.swordless = global.users[global.user_index].SaveData.Swordless;

  link_update_attack_defence();

  // Apply cheats, if applicable, regardless if we're starting a new game or not
  init_gameplay_cheats();
  inventory_update();
}

/// @function user_update_music_sfx()
/// @desc Applies the volume of the music and sound effects. A volume of 0 is muted.
/// @self Id.Instance
function user_update_music_sfx() {
  audio_group_set_gain(audiogroup_Music, global.music_vol, 0);
  audio_group_set_gain(audiogroup_SFX, global.sfx_vol, 0);
}

/// @function user_load_file()
/// @desc Loads every user slot from the Users file. Creates a new file if there is none, or if it cannot
/// be read. In that case, error_msg_inst holds the message box about it.
/// @self Id.Instance
function user_load_file() {
  if (file_exists(USERS_FILE)) {
    var _buffer = xzip_read(USERS_FILE, XZIP_FILE_USERS);
    if (_buffer != -1) {
      var _json_str = buffer_read(_buffer, buffer_string);
      buffer_delete(_buffer);

      global.users = json_parse(_json_str);
      return;
    }
    error_msg_inst = msg_box(text_get("message.user_file_error"),,,, 80);
  }

  global.users = [];
  repeat (global.max_users) {
    array_push(global.users, new user_create());
  }

  xzip_create(USERS_FILE, XZIP_FILE_USERS);

  // The file also holds the high scores of the arcades, which start with a score to beat
  var _high_scores = array_create(8);
  _high_scores[ARCADE_GAME.PITFALL] = 5000;
  _high_scores[ARCADE_GAME.ZERBERK] = 3000;
  _high_scores[ARCADE_GAME.SPORK_INVADERS] = 100;
  var _high_scores_buffer = encode_data_to_buffer(_high_scores);
  xzip_write(USERS_FILE, _high_scores_buffer, XZIP_FILE_ARCADES);
  buffer_delete(_high_scores_buffer);

  user_save();
}
