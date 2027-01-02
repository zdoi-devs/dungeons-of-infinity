/// @description obj_depth_draw_objs Draw Event

if (!draw)
  exit;

for (var _obj_index = 0; _obj_index < object_count; _obj_index++) {
  with (obj_grid[# 0, _obj_index]) {
    event_perform(ev_draw, 0);
  }
}
