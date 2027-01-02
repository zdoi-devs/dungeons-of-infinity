/// @description obj_depth_draw_objs Pre-Draw Event

object_count = 0;
ds_grid_resize(obj_grid, 2, 1);
ds_grid_clear(obj_grid, -1);

for (var _obj_type_index = 0; _obj_type_index < obj_types; _obj_type_index++) {
  var _obj_type = obj_type_list[| _obj_type_index];

  with (_obj_type) {
    if (layer == other.layer) {
      other.object_count++;
      ds_grid_resize(other.obj_grid, 2, other.object_count);
      ds_grid_add(other.obj_grid, 0, other.object_count - 1, self);
      ds_grid_add(other.obj_grid, 1, other.object_count - 1, variable_instance_exists(self, "y_base") ? y_base : y);
    }
  }
}

if (object_count > 0)
  ds_grid_sort(obj_grid, 1, true);

draw = (obj_link.state != LINK_STATE.DEAD);
