/// @description rm_main Creation Code

global.room_template_obj_types[ROOM_TEMPLATE_CLASS.MAIN_UPPER] = ["Water", "CarpetsFull", "Carpets", "Spikes", "WallsUpper", "Doors", "ExtraCeilings", "OutOfBounds", "SplitConnections"];
global.room_template_obj_types[ROOM_TEMPLATE_CLASS.MAIN_LOWER] = ["Water", "CarpetsFull", "Carpets", "Spikes", "WallsLower", "WallsUpper", "Doors", "LowerFloor", "OutOfBounds", "SplitConnections"];
global.room_template_obj_types[ROOM_TEMPLATE_CLASS.STAIRS] = ["Water", "Spikes", "WallsLower", "WallsUpper", "WallsCommon", "Stairs", "Doors", "LowerFloor", "OutOfBounds"];
global.room_template_obj_types[ROOM_TEMPLATE_CLASS.JAILS] = ["Water", "WallsUpper", "Objs", "Doors", "OutOfBounds"];
global.room_template_obj_types[ROOM_TEMPLATE_CLASS.OBSTACLES] = ["Pit", "Water", "CarpetsFull", "FloorObjs", "WallsLower", "Holes", "Spikes", "WallsUpper", "WallsCommon", "Doors"];
global.room_template_obj_types[ROOM_TEMPLATE_CLASS.SECTIONS] = ["Pit", "Water", "Spikes", "WallsLower", "Holes", "WallsUpper", "WallsCommon", "Doors", "LowerFloor", "OutOfBounds"];
global.room_template_obj_types[ROOM_TEMPLATE_CLASS.SPECIAL] = ["Water", "FloorObjs", "WallsLower", "WallsUpper", "Objs", "Doors", "LowerFloor", "OutOfBounds"];
global.room_template_obj_types[ROOM_TEMPLATE_CLASS.OTHER] = ["Pit", "Holes", "Water", "FloorObjs", "WallsLower", "WallsUpper", "WallsCommon", "Objs", "Stairs", "Doors", "LowerFloor", "ExtraCeilings", "OutOfBounds"];
global.room_template_obj_types[ROOM_TEMPLATE_CLASS.VILLAGE] = ["Pit", "Holes", "Water", "FloorObjs", "WallsLower", "WallsUpper", "WallsCommon", "Objs", "Doors", "LowerFloor", "ExtraCeilings", "OutOfBounds"];
global.room_template_obj_types[ROOM_TEMPLATE_CLASS.MINES] = ["Pit", "Holes", "Water", "FloorObjs", "WallsLower", "WallsUpper", "WallsCommon", "Objs", "Stairs", "Doors", "LowerFloor", "OutOfBounds"];

// Make this seperate for each room template type, since not all types need all of these objs, will save on load time
global.room_template_obj_types_section[ROOM_TEMPLATE_CLASS.MAIN_UPPER] = ["SectionArea", "Zones", "Enemies", "SectionWalls", "MovingSpikeBlocks", "RollingSpikes", "GuruBars", "Jails", "Altars", "Kinstones", "Monuments", "Torches", "Crystals", "PotTreasures", "Treasures", "Pots"];
global.room_template_obj_types_section[ROOM_TEMPLATE_CLASS.MAIN_LOWER] = ["Zones", "Enemies", "MovingSpikeBlocks", "GuruBars", "Altars", "Kinstones", "Monuments", "Torches", "Crystals", "PotTreasures", "Treasures", "Pots"];
global.room_template_obj_types_section[ROOM_TEMPLATE_CLASS.STAIRS] = ["Zones", "Enemies", "MovingSpikeBlocks", "Altars", "Kinstones", "Monuments", "Torches", "Crystals", "PotTreasures", "Treasures", "Pots"];
global.room_template_obj_types_section[ROOM_TEMPLATE_CLASS.JAILS] = ["Zones", "Enemies", "Jails", "Altars", "Kinstones", "Monuments", "Torches", "PotTreasures", "Treasures", "Pots"];
global.room_template_obj_types_section[ROOM_TEMPLATE_CLASS.OBSTACLES] = ["Zones", "Enemies", "MovingSpikeBlocks", "RollingSpikes", "GuruBars", "Altars", "Kinstones", "Monuments", "Torches", "Crystals", "PotTreasures", "Treasures", "Pots"];
global.room_template_obj_types_section[ROOM_TEMPLATE_CLASS.SECTIONS] = ["SectionArea", "Enemies", "SectionWalls", "MovingSpikeBlocks", "RollingSpikes", "GuruBars", "Altars", "Kinstones", "Monuments", "Torches", "Crystals", "PotTreasures", "Treasures", "Pots"];
global.room_template_obj_types_section[ROOM_TEMPLATE_CLASS.SPECIAL] = [];
global.room_template_obj_types_section[ROOM_TEMPLATE_CLASS.OTHER] = [];
global.room_template_obj_types_section[ROOM_TEMPLATE_CLASS.VILLAGE] = [];
global.room_template_obj_types_section[ROOM_TEMPLATE_CLASS.MINES] = [];

global.template_objs_that_can_rotate = ds_list_create();
ds_list_add(global.template_objs_that_can_rotate, "PotTreasures", "Kinstones", "Altars", "Jails");

global.room_size_index[1][1] = ROOM_SIZE._1X1;
global.room_size_index[1][2] = ROOM_SIZE._1X2;
global.room_size_index[2][1] = ROOM_SIZE._2X1;
global.room_size_index[2][2] = ROOM_SIZE._2X2;

data_init_door_coordinates();

instance_create_layer(0, 0, "Instances", obj_parse);
