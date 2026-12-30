/// @function init_preview_cam()
/// @desc Fits the F3 preview camera around every room of the level.
function init_preview_cam() {
  // F3 cam, set boundaries so it's full scale with the screen

  var _cam_x1 = 100000;
  var _cam_y1 = 100000;
  var _cam_x2 = 0;
  var _cam_y2 = 0;
  var _rooms = array_length(global.level.Rooms);
  for (var _room_index = 0; _room_index < _rooms; _room_index++) {
    var _room = global.level.Rooms[_room_index];

    var _room_x1 = _room.GridX * 256;
    var _room_y1 = _room.GridY * 256;
    var _room_x2 = _room_x1 + (_room.GridW * 256);
    var _room_y2 = _room_y1 + (_room.GridH * 256);

    if (_room_x1 < _cam_x1)
      _cam_x1 = _room_x1;
    if (_room_y1 < _cam_y1)
      _cam_y1 = _room_y1;
    if (_room_x2 > _cam_x2)
      _cam_x2 = _room_x2;
    if (_room_y2 > _cam_y2)
      _cam_y2 = _room_y2;
  }

  // Make sure camera is square
  var _cam_w = _cam_x2 - _cam_x1;
  var _cam_h = _cam_y2 - _cam_y1;
  if (_cam_w > _cam_h)
    _cam_h = _cam_w;
  if (_cam_h > _cam_w)
    _cam_w = _cam_h;

  camera_set_view_size(view_camera[4], _cam_w, _cam_h);

  // Centre cam
  camera_set_view_pos(view_camera[4], _cam_x1, _cam_y1);
}
