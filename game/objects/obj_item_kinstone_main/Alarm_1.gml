/// @description obj_item_kinstone_main Alarm 1 Event - Drop the treasure

sound_play(SND_KINSTONE_TREASURE_DROP);
base_y = y + 32;
base_y_other = y + 32;
state = KINSTONE_STATE.TREASURE_DROP;
