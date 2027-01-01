#macro GAME_DIR_DATA "data\\"
#macro GAME_DIR_DATA_CONTROLLERS GAME_DIR_DATA + "controller_db\\"
#macro GAME_FILE_DUNGEON_TEMPLATES GAME_DIR_DATA + "data_d"
#macro GAME_FILE_ROOM_TEMPLATES GAME_DIR_DATA + "data_r"
#macro GAME_FILE_SOUNDS GAME_DIR_DATA + "sounds.json"
#macro GAME_FILE_TEXT GAME_DIR_DATA + "text.xlsx"
#macro GAME_DIR_SPC "spc\\"

// Column of the text workbook that is used for texts without a translation
#macro TEXT_LANGUAGE_DEFAULT "ENG"

#macro USERS_FILE "Users"
#macro XZIP_FILE_USERS "UserData"
#macro XZIP_FILE_ARCADES "AHS"

#macro VERSION "1.2.3 CE"

#macro DEBUG false

#macro DIR_NONE 0

#macro DIR_UP 1
#macro DIR_TOP 1
#macro DIR_DOWN 2
#macro DIR_BOTTOM 2
#macro DIR_LEFT 3
#macro DIR_RIGHT 4
#macro DIR_ALL 5
#macro DIR_TOP_LEFT 6
#macro DIR_TOP_RIGHT 7
#macro DIR_BOTTOM_LEFT 8
#macro DIR_BOTTOM_RIGHT 9

#macro TOP_BOTTOM 0
#macro LEFT_RIGHT 1

#macro CORNER_TOP_LEFT 0
#macro CORNER_TOP_RIGHT 1
#macro CORNER_BOTTOM_LEFT 2
#macro CORNER_BOTTOM_RIGHT 3

#macro HORIZONTAL 1
#macro VERTICAL 2

#macro LOWER 0
#macro UPPER 1
#macro UPPER_LOWER 2

#macro NO 0
#macro YES 1

#macro TILESET_W 156
#macro VILLAGE_TILES_Y 76
#macro LEVEL_TILES_Y (4 + ((global.level.Index - 1) * 6))
#macro LEVEL_TILES_Y_AGHANIM2 (4 + ((DUNGEON_LEVEL.AGHANIM1 - 1) * 6))
#macro WATER_TILE_S (global.level.Index == DUNGEON_LEVEL.MINES ? 92 : (global.level.Index == DUNGEON_LEVEL.AGHANIM1 ? 98 : 86))

// Size of the whole picture in game pixels, and how many pixels of the application surface each of them has
#macro SCREEN_W 400
#macro SCREEN_H 225
#macro SCREEN_SURFACE_SCALE 4

#macro CAM_W 256
#macro CAM_H 224
