/// @description obj_item_fairy Begin Step Event

if (setup) {
  contain_x1 = global.level.Rooms[global.current_room_index].x + 16;
  contain_y1 = global.level.Rooms[global.current_room_index].y + 16;
  contain_x2 = global.level.Rooms[global.current_room_index].x2 - 16;
  contain_y2 = global.level.Rooms[global.current_room_index].y2 - 16;

  setup = false;
}
