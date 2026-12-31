/// @description obj_pendant_alert Create Event - Message that a secret door is near

alpha = 0;
alpha_inc = 0.1;
_init = true;
_end_reached = false;
str = text_get("message.secret_door");

audio_play_sound(snd_rupee_get, 1, false);
