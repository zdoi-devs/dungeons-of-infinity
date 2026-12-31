/// @description obj_boss_heart_crystal Alarm 1 Event - Drop the crystal

item_spawn(ITEM_CLASS.CRYSTAL, -100, -100, ITEM_FROM.ENEMY, ITEM_SPAWN_TYPE.DROP_SKY, UPPER);
audio_play_sound(snd_item_falling_sky, 1, false);
instance_destroy(id);
