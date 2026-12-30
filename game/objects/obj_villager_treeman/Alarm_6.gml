/// @description obj_villager_treeman Alarm 6 Event - Repeat the sound

if (play_sound) {
  audio_play_sound(snd_sword_beam, 1, false);
  alarm[6] = beam_sound_delay;
}
