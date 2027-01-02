/// @description obj_link Alarm 1 Event - Push Init Delay

if (global.paused)
  exit; // This might still activate if paused after this alarm was set, so exit

if (state == LINK_STATE.STAR)
  exit;

link_update_state(LINK_STATE.PUSHING);

var _walls = ds_list_size(collided_wall_list);
var _walls_touching_list = ds_list_create();

// If there's more than 1 wall we're colliding with, it's still possible to move if Link is more in front of one than the other.
// We only need to check this if there's more than 1 wall
var _walls_touching, _wall_inst;
if (_walls > 1) {
  // Check a gap in front of link to make sure there's only mostly 1 block in front. This prevents a block from being pushed if standing in front of 2 touching blocks

  var _w = 10;
  switch (facing) {
    case DIR_LEFT:
      _walls_touching = collision_rectangle_list(bbox_left - 4, bbox_top + _w, bbox_left, bbox_bottom - _w, obj_push_block, false, true, _walls_touching_list, false);
      break;
    case DIR_RIGHT:
      _walls_touching = collision_rectangle_list(bbox_right, bbox_top + _w, bbox_right + 4, bbox_bottom - _w, obj_push_block, false, true, _walls_touching_list, false);
      break;
    case DIR_UP:
      _walls_touching = collision_rectangle_list(bbox_left + _w, bbox_top - 4, bbox_right - _w, bbox_top, obj_push_block, false, true, _walls_touching_list, false);
      break;
    case DIR_DOWN:
      _walls_touching = collision_rectangle_list(bbox_left + _w, bbox_bottom, bbox_right - _w, bbox_bottom + 4, obj_push_block, false, true, _walls_touching_list, false);
      break;
  }

  if (_walls_touching != 1) { // We're touching more than 1 wall in that narrow space, so we can't move it
    ds_list_destroy(_walls_touching_list);
    exit;
  } else {
    _wall_inst = _walls_touching_list[| 0];
  }
} else {
  _wall_inst = collided_wall_list[| 0];
}

ds_list_destroy(_walls_touching_list);

if (!instance_exists(_wall_inst))
  exit;

// Check to see if the wall inst is a block, if so move it
if (_wall_inst.object_index == obj_push_block) {
  var _allowed = (facing == _wall_inst.allowed_dir || _wall_inst.allowed_dir == DIR_ALL);

  if (_allowed && !_wall_inst.moved && !_wall_inst.move_start) {
    // Check if there's another wall where block is moving. If not, move the block
    var _wall_check_dist_x = pushing_dir_x * 16;
    var _wall_check_dist_y = pushing_dir_y * 16;
    if (!collision_rectangle(_wall_inst.x + _wall_check_dist_x, _wall_inst.y + _wall_check_dist_y, _wall_inst.x + 15 + _wall_check_dist_x, _wall_inst.y + 15 + _wall_check_dist_y, obj_wall, false, true)) {
      _wall_inst.move_start = true;
      _wall_inst.move_x = pushing_dir_x * 0.75;
      _wall_inst.move_y = pushing_dir_y * 0.75;
      clear_tile_block(_wall_inst.tmid, _wall_inst.x, _wall_inst.y, 2, 2);
    }
  }
}
