/// @description obj_crystal_end Alarm 1 Event - Sparkles 0

if (!c_visible[0])
  exit;

var _inst = instance_create_layer(cx[0] + irandom_range(-5, 5), cy[0] - cz[0] - irandom(14), "ObjsHighest", obj_sparkle);
_inst.depth -= 10;
alarm[1] = irandom_range(12, 20);
