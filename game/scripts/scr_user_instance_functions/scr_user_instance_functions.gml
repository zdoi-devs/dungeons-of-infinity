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
