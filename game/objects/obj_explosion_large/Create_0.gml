/// @description obj_explosion_large Create Event - Large explosion

event_inherited();

instance_create_layer(x, y, layer, obj_explosion_light);

audio_play_sound(snd_bomb_blow, 1, false);
