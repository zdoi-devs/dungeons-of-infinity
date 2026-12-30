/// @description obj_zerberk_robot_destroyed Animation End Event

instance_destroy(id);

if (instance_number(obj_zerberk_robot) == 0) {
  global.arcade_active_inst.end_wall_data[0][global.arcade_active_inst.end_wall_data[1]] = 0;
}
