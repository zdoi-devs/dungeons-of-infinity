/// @description obj_boss_lanmola Alarm 0 Event - Section Spawn

if (section_count < 7) {
  var _section_obj = (section_count == 6 ? obj_boss_lanmola_tail : obj_boss_lanmola_body);

  var _var_struct = { floor_level: UPPER, item_holding: noone, section_id: 0, room_index: 0 };
  var _inst = instance_create_layer(start_x, start_y, "Objs_Upper", _section_obj, _var_struct);
  _inst.section_index = section_index;
  _inst.vx = start_vx;
  _inst.vy = start_vy;
  _inst.angle = start_angle;
  _inst.path = path;
  if (obj_boss_lanmola_c.destroyed[section_index])
    _inst.draw = false;

  ds_list_add(obj_boss_lanmola_c.section_inst_list[section_index], _inst);

  section_count++;

  if (_section_obj == obj_boss_lanmola_tail)
    instance_destroy(obj_boss_lanmola_c.dirt_splash_inst[section_index]);

  alarm[0] = section_spawn_time;
}
