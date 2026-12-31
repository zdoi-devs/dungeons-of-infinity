/// @description obj_npc Clean Up Event

if (ds_exists(db_script, ds_type_grid))
  ds_grid_destroy(db_script);
if (wall_inst != noone)
  instance_destroy(wall_inst);
