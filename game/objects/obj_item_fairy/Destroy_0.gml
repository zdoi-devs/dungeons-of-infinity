/// @description obj_item_fairy Destroy Event

event_inherited();

var i = ds_list_find_index(global.large_map_items, id);
if (i != -1) {
  ds_list_delete(global.large_map_items, i);
}

if (instance_number(obj_item_fairy) <= 1 && global.level.Rooms[global.current_room_index].room_song_index == SONG_INDEX.FAIRY) {
  // If that was last fairy in room, and it was a fairy room, change the room music back to dungeon music
  global.level.Rooms[global.current_room_index].room_song_index = global.music_level_song_index[global.level.Index];
}
