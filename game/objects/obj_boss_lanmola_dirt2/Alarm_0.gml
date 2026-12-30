/// @description obj_boss_lanmola_dirt2 Alarm 0 Event - Lanmola comes up

var _var_struct = { section_index: section_index, floor_level: UPPER, item_holding: noone, section_id: 0, room_index: 0 };
var _inst = instance_create_layer(x, y, "Objs_Upper", obj_boss_lanmola, _var_struct);
_inst.energy_index = obj_boss_lanmola_c.energy_index;
_inst.energy = obj_boss_lanmola_c.energy[section_index];

ds_list_clear(obj_boss_lanmola_c.section_inst_list[section_index]);
ds_list_add(obj_boss_lanmola_c.section_inst_list[section_index], _inst);

obj_boss_lanmola_c.dirt_splash_inst[section_index] = instance_create_layer(x, y, "ObjsFloor_Upper", obj_boss_lanmola_dirt_splash);

audio_play_sound_stopall(snd_sand1);
audio_play_sound_stopall(snd_sand2);

var _s = 2.25;
var _rock = instance_create_layer(x, y, "ObjsFloor_Upper", obj_boss_lanmola_rock);
_rock.vx = _s;
_rock.vy = -_s;
_rock = instance_create_layer(x, y, "ObjsFloor_Upper", obj_boss_lanmola_rock);
_rock.vx = -_s;
_rock.vy = -_s;
_rock = instance_create_layer(x, y, "ObjsFloor_Upper", obj_boss_lanmola_rock);
_rock.vx = _s;
_rock.vy = _s;
_rock = instance_create_layer(x, y, "ObjsFloor_Upper", obj_boss_lanmola_rock);
_rock.vx = -_s;
_rock.vy = _s;
if (obj_boss_lanmola_c.boss_count == 1) {
  _rock = instance_create_layer(x, y, "ObjsFloor_Upper", obj_boss_lanmola_rock);
  _rock.vx = _s;
  _rock.vy = 0;
  _rock = instance_create_layer(x, y, "ObjsFloor_Upper", obj_boss_lanmola_rock);
  _rock.vx = -_s;
  _rock.vy = 0;
  _rock = instance_create_layer(x, y, "ObjsFloor_Upper", obj_boss_lanmola_rock);
  _rock.vx = 0;
  _rock.vy = _s;
  _rock = instance_create_layer(x, y, "ObjsFloor_Upper", obj_boss_lanmola_rock);
  _rock.vx = 0;
  _rock.vy = -_s;
}
instance_destroy(id);
