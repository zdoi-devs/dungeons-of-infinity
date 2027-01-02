/// @description obj_sign Clean Up Event

ds_grid_destroy(db_script);
if (instance_exists(wall_obj))
  instance_destroy(wall_obj);
