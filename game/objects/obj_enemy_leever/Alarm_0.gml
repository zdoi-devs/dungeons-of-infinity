/// @description obj_enemy_leever Alarm 0 Event - Wake

if (!initial_wake_done || obj_link.cape) {
  // So the first time they wake they don't appear under Link. Future wakes will be under Link
  initial_wake_done = true;
} else {
  var _buffer = 64;
  x = clamp(obj_link.x, global.level.Rooms[room_index].x + _buffer, global.level.Rooms[room_index].x2 - _buffer);
  var _y = clamp(obj_link.y, global.level.Rooms[room_index].y + _buffer, global.level.Rooms[room_index].y2 - _buffer);
  obj_set_y(_y);
}
enemy_update_state(ENEMY_STATE.WAKE);
