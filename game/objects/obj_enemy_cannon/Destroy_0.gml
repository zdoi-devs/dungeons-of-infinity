/// @description obj_enemy_cannon Destroy Event

event_inherited();

if (instance_exists(wall_inst))
  instance_destroy(wall_inst);
