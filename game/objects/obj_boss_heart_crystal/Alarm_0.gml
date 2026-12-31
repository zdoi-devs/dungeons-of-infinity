/// @description obj_boss_heart_crystal Alarm 0 Event - Drop the heart container

var _room_index = dungeon_get_room_index(x, y);
var _heart_x = clamp(x, CURRENT_ROOM.x + 48, CURRENT_ROOM.x + 208);
var _heart_y = clamp(y, CURRENT_ROOM.y + 50, CURRENT_ROOM.y + 208);

item_spawn(ITEM_CLASS.HEART_PIECE, _heart_x, _heart_y, ITEM_FROM.ENEMY, ITEM_SPAWN_TYPE.DROP_VERY_HIGH, UPPER);

spawned_heart = true;
