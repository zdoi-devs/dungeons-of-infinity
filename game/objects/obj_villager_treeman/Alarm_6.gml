/// @description obj_villager_treeman Alarm 6 Event - Repeat the sound

if (play_sound) {
  sound_play(SND_SWORD_BEAM);
  alarm[6] = beam_sound_delay;
}
