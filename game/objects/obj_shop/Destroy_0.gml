/// @description obj_shop Destroy Event

if (shop_keeper_inst != noone)
  instance_destroy(shop_keeper_inst);
ds_grid_destroy(db_script);
