/// @description obj_enemy_guru_bar Destroy Event

for (var i = 0; i < guru_count; i++) {
  if (!instance_exists(guru_inst[i]))
    continue;
  instance_destroy(guru_inst[i]);
}

instance_destroy(wall_inst);
