/// @description obj_npc_old_lady Alarm 1 Event - Start reading the letter

// Start reading letter
state = NPC_STATE_OLD_LADY.LETTER;
db_init = true;

music_fade(0, 90, SONG_INDEX.VILLAGE_LETTER);
