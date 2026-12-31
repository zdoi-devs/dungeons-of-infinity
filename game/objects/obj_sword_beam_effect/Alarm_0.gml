/// @description obj_sword_beam_effect Alarm 0 Event - Repeat the sound

beam_sound = audio_play_sound(snd_sword_beam, 1, false);
alarm[0] = beam_sound_delay;
