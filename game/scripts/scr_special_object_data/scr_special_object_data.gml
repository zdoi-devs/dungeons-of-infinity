// Feather disable GM2064

enum SPECIAL_DUNGEON_OBJ {
  NONE,
  KEY,
  CRYSTAL,
  DOOR_SWITCH,
  WARP,
  SPECIAL_ROOM,
  BOSS,
  HOUSE,
  JAIL,
  JAIL_KEY,
  ENEMY_TRAP
}

enum SPECIAL_OBJ {
  POT,
  TREASURE,
  CRYSTAL,
  TORCH,
  HEART_GUY,
  DEAD_GUY,
  WARP,
  WARP_DEST,
  STAR
}
#macro SPECIAL_OBJ_TYPES 9

enum SPECIAL_OBJ_TEMPLATE {
  POT,
  TREASURE,
  CRYSTAL,
  POT_TREASURE,
  TORCHES
}

#macro SPAWN_METHOD_COUNT_KEY 7
enum SPAWN_METHOD_KEY {
  POT,
  TREASURE,
  TREASURE_SWITCH,
  ENEMY,
  DEAD_GUY,
  MONUMENT,
  ALTAR
}

#macro SPAWN_METHOD_COUNT_TREASURE 4
enum SPAWN_METHOD_TREASURE {
  NORMAL,
  SWITCH,
  MONUMENT,
  ALTAR
}

#macro SPAWN_METHOD_COUNT_OBJ 2
enum SPAWN_METHOD_OBJ {
  NORMAL,
  SWITCH
}

enum OBJ_IN_UNUSED_ZONE {
  NO_UNUSED_ZONE,
  OUTSIDE,
  INSIDE
}

enum USED_SPACE_TYPE {
  OBJ,
  ENEMY,
  IGNORE_ENEMY
}

global.spike_tile_id[0] = get_tile_id(20, 0);
global.spike_tile_id[1] = get_tile_id(20, 1);

global.template_objs_that_can_rotate = ds_list_create();
ds_list_add(global.template_objs_that_can_rotate, "PotTreasures", "Kinstones", "Altars", "Jails");

// Array which hold the obj template name the special obj should use
global.special_obj_template_type = array_create(SPECIAL_OBJ_TYPES);
global.special_obj_template_type[SPECIAL_OBJ.POT][0] = "Pots";
global.special_obj_template_type[SPECIAL_OBJ.TREASURE][0] = "Treasures";
global.special_obj_template_type[SPECIAL_OBJ.TREASURE][1] = "PotTreasures";
global.special_obj_template_type[SPECIAL_OBJ.CRYSTAL][0] = "Crystals";
global.special_obj_template_type[SPECIAL_OBJ.TORCH][0] = "Torches";
global.special_obj_template_type[SPECIAL_OBJ.HEART_GUY][0] = "Treasures";
global.special_obj_template_type[SPECIAL_OBJ.HEART_GUY][1] = "PotTreasures";
global.special_obj_template_type[SPECIAL_OBJ.DEAD_GUY][0] = "PotTreasures";
global.special_obj_template_type[SPECIAL_OBJ.WARP][0] = "Crystals";
global.special_obj_template_type[SPECIAL_OBJ.WARP_DEST][0] = "Crystals";
global.special_obj_template_type[SPECIAL_OBJ.STAR][0] = "Crystals";
