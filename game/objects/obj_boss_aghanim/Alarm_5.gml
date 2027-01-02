/// @description obj_boss_aghanim Alarm 5 Event - First intro message

music_play(SONG_INDEX.BOSS_FINAL);
if (!global.speedrun) {
  msg_box(intro_msg1_str);
}
intro_msg1 = true;
