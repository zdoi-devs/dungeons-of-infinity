/// @description obj_dungeon_grid Step Event - Handles every button, then moves and zooms the grid

var _reset_view = false;

if (btn_dungeon_new.clicked_l) {
  dungeon_new();
  _reset_view = true;
}

if (btn_dungeon_del.clicked_l) {
  msg_box_dungeon_del = msg_box_create("Are you sure you want to delete this dungeon?", true);
}

switch (msg_box_check(msg_box_dungeon_del)) {
  case MSG_BOX.NO:
    instance_destroy(msg_box_dungeon_del);
    break;
  case MSG_BOX.YES:
    instance_destroy(msg_box_dungeon_del);
    array_delete(global.data_dungeons[global.dungeon_class], global.dungeon_index, 1);
    var _dungeons = array_length(global.data_dungeons[global.dungeon_class]);
    if (_dungeons == 0) {
      dungeon_new();
    } else {
      if (global.dungeon_index == _dungeons)
        global.dungeon_index--;
      room_buttons_load_from_dungeon();
    }
    _reset_view = true;
    break;
}

_reset_view = dungeon_grid_step_select_dungeon(_reset_view);

dungeon_grid_step_room_size();

if (dungeon_grid_step_delete_room())
  exit;

dungeon_grid_step_click_room();

if (array_length(global.data_dungeons[global.dungeon_class][global.dungeon_index][$ "Rooms"]) > 0) {
  var _active_room = global.data_dungeons[global.dungeon_class][global.dungeon_index][$ "Rooms"][global.active_room];

  dungeon_grid_step_set_section(_active_room);

  dungeon_grid_step_section_type(_active_room);

  dungeon_grid_step_special_object(_active_room);

  if (btn_warp_clear.clicked_l) {
    _active_room[$ "Warp_DestGridPosition"] = -1;
    warp_set = false;
  }
  if (btn_warp_set.clicked_l) {
    _active_room[$ "Warp_DestGridPosition"] = -1;
    warp_room_index = global.active_room;
    warp_set = true;
  }

  // Dungeon shifting

  _reset_view = dungeon_grid_step_shift(_reset_view);
}

if (btn_reset_grid.clicked_l || _reset_view) {
  camera_set_view_size(view_camera[1], original_cam_w, original_cam_h);
  camera_set_view_pos(view_camera[1], 0, 1200);
  cam_current_w = original_cam_w;
  cam_current_h = original_cam_h;
}

// Panning and Zooming

if (mouse_y < 1200)
  exit;

dungeon_grid_step_zoom();

dungeon_grid_step_pan();
