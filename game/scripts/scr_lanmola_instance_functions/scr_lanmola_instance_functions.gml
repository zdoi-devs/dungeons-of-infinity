// Feather disable GM2064

/// @function lanmola_update()
/// @desc Moves the Lanmola's head along its path and height curve.
/// @self Id.Instance
function lanmola_update() {
  switch (path) {
    case path_lanmola_1:
      vz = path_get_y(path, time) / 45;
      time += 0.0075;
      break;
    case path_lanmola_2:
      vz = path_get_y(path, time) / 85;
      time += 0.0065;
      break;
    case path_lanmola_3:
      vz = path_get_y(path, time) / 40;
      time += 0.015;
      break;
  }

  z += vz;

  if (vz < 0 && z <= 8) {
    instance_destroy(id);

    if (object_index == obj_boss_lanmola) {
      obj_boss_lanmola_c.dirt_splash_inst[section_index] = instance_create_layer(x, y, "ObjsFloor_Upper", obj_boss_lanmola_dirt_splash);
    }

    if (object_index == obj_boss_lanmola_tail) {
      instance_destroy(obj_boss_lanmola_c.dirt_splash_inst[section_index]);
      obj_boss_lanmola_c.alarm[section_index] = lanmola_spawn_delay();
    }
  }
}

/// @function lanmola_section_destroy(_id)
/// @desc Destroys the last body section of a dying Lanmola.
/// @self Id.Instance
/// @param {Real} _id Which Lanmola
function lanmola_section_destroy(_id) {
  var _list_size = ds_list_size(section_inst_list[_id]);
  var _last_index = _list_size - 1;
  var _section_inst = ds_list_find_value(section_inst_list[_id], _last_index);

  instance_create_layer(_section_inst.x, _section_inst.y, "ObjsHighest", obj_explosion_large, { floor_level: floor_level });
  if (_last_index > 0) {
    ds_list_delete(section_inst_list[_id], _last_index);
    alarm[7 + _id] = section_destroy_delay;
  } else {
    curse_check_task(CURSE_TASKS.KILL);
    global.stats_to_add[STAT.MONSTERS]++;
  }
  instance_destroy(_section_inst);
}
