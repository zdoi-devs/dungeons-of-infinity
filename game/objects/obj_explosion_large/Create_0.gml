/// @description obj_explosion_large Create Event - Large explosion

event_inherited();

instance_create_layer(x, y, layer, obj_explosion_light);

sound_play(SND_BOMB_BLOW);
