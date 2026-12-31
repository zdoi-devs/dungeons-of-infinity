enum SONG_INDEX {
  NONE,
  START,
  CASTLE,
  DUNGEON1,
  DUNGEON2,
  DUNGEON3,
  VILLAGE,
  VILLAGE_CAVE,
  VILLAGE_STORE,
  VILLAGE_PUB,
  VILLAGE_ARCADE,
  VILLAGE_LETTER,
  MINES,
  FAIRY,
  GEM_POND,
  WISH_ROOM,
  STAR,
  LETTER,
  TMNT,
  BOSS,
  BOSS_FINAL_HALLWAY,
  BOSS_FINAL
}

enum MUSIC_STATE {
  STOPPED,
  PLAYING,
  WAITING
}

#macro SONG_FADE_LEN_CAMERA_TRANSITION 70
#macro SONG_FADE_LEN_HOUSE 70
#macro SONG_FADE_LEN_NEXT_LEVEL 80

/// @function music_init_data()
/// @desc Fills the table with the intro and main track of every song.
function music_init_data() {
  global.music_song_asset[SONG_INDEX.NONE]               = { intro: noone,                main: noone };
  global.music_song_asset[SONG_INDEX.START]              = { intro: mus_start_intro,      main: mus_start_main };
  global.music_song_asset[SONG_INDEX.CASTLE]             = { intro: mus_castle_intro,     main: mus_castle_main };
  global.music_song_asset[SONG_INDEX.DUNGEON1]           = { intro: mus_dungeon1_intro,   main: mus_dungeon1_main };
  global.music_song_asset[SONG_INDEX.DUNGEON2]           = { intro: mus_dungeon2_intro,   main: mus_dungeon2_main };
  global.music_song_asset[SONG_INDEX.DUNGEON3]           = { intro: mus_dungeon3_intro,   main: mus_dungeon3_main };
  global.music_song_asset[SONG_INDEX.VILLAGE]            = { intro: mus_village_intro,    main: mus_village_main };
  global.music_song_asset[SONG_INDEX.VILLAGE_CAVE]       = { intro: mus_cave_intro,       main: mus_cave_main };
  global.music_song_asset[SONG_INDEX.VILLAGE_STORE]      = { intro: noone,                main: mus_village_store };
  global.music_song_asset[SONG_INDEX.VILLAGE_PUB]        = { intro: noone,                main: mus_village_pub };
  global.music_song_asset[SONG_INDEX.VILLAGE_ARCADE]     = { intro: noone,                main: mus_village_arcade };
  global.music_song_asset[SONG_INDEX.VILLAGE_LETTER]     = { intro: noone,                main: mus_village_letter };
  global.music_song_asset[SONG_INDEX.MINES]              = { intro: noone,                main: mus_mines };
  global.music_song_asset[SONG_INDEX.FAIRY]              = { intro: mus_fairy_intro,      main: mus_fairy_main };
  global.music_song_asset[SONG_INDEX.GEM_POND]           = { intro: noone,                main: mus_gem_pond };
  global.music_song_asset[SONG_INDEX.WISH_ROOM]          = { intro: mus_wish_room_intro,  main: mus_wish_room_main };
  global.music_song_asset[SONG_INDEX.STAR]               = { intro: noone,                main: mus_star };
  global.music_song_asset[SONG_INDEX.LETTER]             = { intro: noone,                main: mus_village_letter };
  global.music_song_asset[SONG_INDEX.TMNT]               = { intro: mus_tmnt_intro,       main: mus_tmnt_main };
  global.music_song_asset[SONG_INDEX.BOSS]               = { intro: mus_boss_intro,       main: mus_boss_main };
  global.music_song_asset[SONG_INDEX.BOSS_FINAL_HALLWAY] = { intro: noone,                main: mus_boss_final_hallway };
  global.music_song_asset[SONG_INDEX.BOSS_FINAL]         = { intro: mus_boss_final_intro, main: mus_boss_final_main };

  global.music_level_song_index = [SONG_INDEX.START,
    SONG_INDEX.CASTLE,
    SONG_INDEX.CASTLE,
    SONG_INDEX.CASTLE,
    SONG_INDEX.DUNGEON1,
    SONG_INDEX.DUNGEON1,
    SONG_INDEX.VILLAGE_CAVE,
    SONG_INDEX.DUNGEON2,
    SONG_INDEX.DUNGEON1,
    SONG_INDEX.DUNGEON1,
    SONG_INDEX.MINES,
    SONG_INDEX.DUNGEON2,
    SONG_INDEX.DUNGEON3,
    SONG_INDEX.BOSS_FINAL_HALLWAY
  ];
}
