/// @description obj_boss_lanmola_dirt2 Alarm 0 Event - Lanmola comes up

var _var_struct = { section_index: section_index, floor_level: UPPER, item_holding: noone, section_id: 0, room_index: 0 };
var _inst = instance_create_layer(x, y, "Objs_Upper", obj_boss_lanmola, _var_struct);
_inst.energy_index = obj_boss_lanmola_c.energy_index;
_inst.energy = obj_boss_lanmola_c.energy[section_index];

ds_list_clear(obj_boss_lanmola_c.section_inst_list[section_index]);
ds_list_add(obj_boss_lanmola_c.section_inst_list[section_index], _inst);
if (obj_boss_lanmola_c.alttp_logic) {
  with (_inst) {
    lanmola_spawn_sections();
  }
}

obj_boss_lanmola_c.dirt_splash_inst[section_index] = instance_create_layer(x, y, "ObjsFloor_Upper", obj_boss_lanmola_dirt_splash);

sound_restart(SND_SAND1);
sound_restart(SND_SAND2);

// In ALttP, the rocks are centered, and the diagonal ones are not faster than the others
var _alttp_logic = obj_boss_lanmola_c.alttp_logic;
var _rock_offset = _alttp_logic ? 4 : 0;
var _s = 2.25;
var _diagonal_s = _alttp_logic ? 1.75 : _s;

var _rock_speeds = [[_diagonal_s, -_diagonal_s], [-_diagonal_s, -_diagonal_s], [_diagonal_s, _diagonal_s], [-_diagonal_s, _diagonal_s]];
if (obj_boss_lanmola_c.boss_count == 1)
  array_push(_rock_speeds, [_s, 0], [-_s, 0], [0, _s], [0, -_s]);

for (var i = 0; i < array_length(_rock_speeds); i++) {
  var _rock = instance_create_layer(x - _rock_offset, y - _rock_offset, "ObjsFloor_Upper", obj_boss_lanmola_rock);
  _rock.vx = _rock_speeds[i][0];
  _rock.vy = _rock_speeds[i][1];
}

instance_destroy(id);
