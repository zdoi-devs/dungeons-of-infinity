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
/// @desc Fills the table with the intro and main track of every song. Songs from SPC files have no separate
/// intro, because the files contain it.
function music_init_data() {
  global.music_song_asset[SONG_INDEX.NONE]               = { intro: noone,                main: noone };
  global.music_song_asset[SONG_INDEX.START]              = { intro: noone,                main: MUS_START };
  global.music_song_asset[SONG_INDEX.CASTLE]             = { intro: noone,                main: MUS_CASTLE };
  global.music_song_asset[SONG_INDEX.DUNGEON1]           = { intro: noone,                main: MUS_DUNGEON1 };
  global.music_song_asset[SONG_INDEX.DUNGEON2]           = { intro: noone,                main: MUS_DUNGEON2 };
  global.music_song_asset[SONG_INDEX.DUNGEON3]           = { intro: noone,                main: MUS_DUNGEON3 };
  global.music_song_asset[SONG_INDEX.VILLAGE]            = { intro: noone,                main: MUS_VILLAGE };
  global.music_song_asset[SONG_INDEX.VILLAGE_CAVE]       = { intro: noone,                main: MUS_CAVE };
  global.music_song_asset[SONG_INDEX.VILLAGE_STORE]      = { intro: noone,                main: MUS_VILLAGE_STORE };
  global.music_song_asset[SONG_INDEX.VILLAGE_PUB]        = { intro: noone,                main: MUS_VILLAGE_PUB };
  global.music_song_asset[SONG_INDEX.VILLAGE_ARCADE]     = { intro: noone,                main: MUS_VILLAGE_ARCADE };
  global.music_song_asset[SONG_INDEX.VILLAGE_LETTER]     = { intro: noone,                main: MUS_VILLAGE_LETTER };
  global.music_song_asset[SONG_INDEX.MINES]              = { intro: noone,                main: MUS_MINES };
  global.music_song_asset[SONG_INDEX.FAIRY]              = { intro: noone,                main: MUS_FAIRY };
  global.music_song_asset[SONG_INDEX.GEM_POND]           = { intro: noone,                main: MUS_GEM_POND };
  global.music_song_asset[SONG_INDEX.WISH_ROOM]          = { intro: noone,                main: MUS_WISH_ROOM };
  global.music_song_asset[SONG_INDEX.STAR]               = { intro: noone,                main: MUS_STAR };
  global.music_song_asset[SONG_INDEX.LETTER]             = { intro: noone,                main: MUS_VILLAGE_LETTER };
  global.music_song_asset[SONG_INDEX.TMNT]               = { intro: noone,                main: MUS_TMNT };
  global.music_song_asset[SONG_INDEX.BOSS]               = { intro: noone,                main: MUS_BOSS };
  global.music_song_asset[SONG_INDEX.BOSS_FINAL_HALLWAY] = { intro: noone,                main: MUS_BOSS_FINAL_HALLWAY };
  global.music_song_asset[SONG_INDEX.BOSS_FINAL]         = { intro: noone,                main: MUS_BOSS_FINAL };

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
