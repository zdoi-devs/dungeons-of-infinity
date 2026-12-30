/// @description obj_item_kinstone_main Alarm 1 Event - Drop the treasure

audio_play_sound(snd_kinstone_treasure_drop2, 1, false);
base_y = y + 32;
base_y_other = y + 32;
state = KINSTONE_STATE.TREASURE_DROP;
