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
  global.music_song_asset[SONG_INDEX.START]              = { intro: MUS_START_INTRO,      main: MUS_START_MAIN };
  global.music_song_asset[SONG_INDEX.CASTLE]             = { intro: MUS_CASTLE_INTRO,     main: MUS_CASTLE_MAIN };
  global.music_song_asset[SONG_INDEX.DUNGEON1]           = { intro: MUS_DUNGEON1_INTRO,   main: MUS_DUNGEON1_MAIN };
  global.music_song_asset[SONG_INDEX.DUNGEON2]           = { intro: MUS_DUNGEON2_INTRO,   main: MUS_DUNGEON2_MAIN };
  global.music_song_asset[SONG_INDEX.DUNGEON3]           = { intro: MUS_DUNGEON3_INTRO,   main: MUS_DUNGEON3_MAIN };
  global.music_song_asset[SONG_INDEX.VILLAGE]            = { intro: MUS_VILLAGE_INTRO,    main: MUS_VILLAGE_MAIN };
  global.music_song_asset[SONG_INDEX.VILLAGE_CAVE]       = { intro: MUS_CAVE_INTRO,       main: MUS_CAVE_MAIN };
  global.music_song_asset[SONG_INDEX.VILLAGE_STORE]      = { intro: noone,                main: MUS_VILLAGE_STORE };
  global.music_song_asset[SONG_INDEX.VILLAGE_PUB]        = { intro: noone,                main: MUS_VILLAGE_PUB };
  global.music_song_asset[SONG_INDEX.VILLAGE_ARCADE]     = { intro: noone,                main: MUS_VILLAGE_ARCADE };
  global.music_song_asset[SONG_INDEX.VILLAGE_LETTER]     = { intro: noone,                main: MUS_VILLAGE_LETTER };
  global.music_song_asset[SONG_INDEX.MINES]              = { intro: noone,                main: MUS_MINES };
  global.music_song_asset[SONG_INDEX.FAIRY]              = { intro: MUS_FAIRY_INTRO,      main: MUS_FAIRY_MAIN };
  global.music_song_asset[SONG_INDEX.GEM_POND]           = { intro: noone,                main: MUS_GEM_POND };
  global.music_song_asset[SONG_INDEX.WISH_ROOM]          = { intro: MUS_WISH_ROOM_INTRO,  main: MUS_WISH_ROOM_MAIN };
  global.music_song_asset[SONG_INDEX.STAR]               = { intro: noone,                main: MUS_STAR };
  global.music_song_asset[SONG_INDEX.LETTER]             = { intro: noone,                main: MUS_VILLAGE_LETTER };
  global.music_song_asset[SONG_INDEX.TMNT]               = { intro: MUS_TMNT_INTRO,       main: MUS_TMNT_MAIN };
  global.music_song_asset[SONG_INDEX.BOSS]               = { intro: MUS_BOSS_INTRO,       main: MUS_BOSS_MAIN };
  global.music_song_asset[SONG_INDEX.BOSS_FINAL_HALLWAY] = { intro: noone,                main: MUS_BOSS_FINAL_HALLWAY };
  global.music_song_asset[SONG_INDEX.BOSS_FINAL]         = { intro: MUS_BOSS_FINAL_INTRO, main: MUS_BOSS_FINAL_MAIN };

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
