/// @description obj_crystal_end Alarm 2 Event - Sparkles 1

if (!c_visible[1])
  exit;

instance_create_layer(cx[1] + irandom_range(-8, 8), cy[1] - cz[1] - irandom(16), "ObjsHigher_Upper", obj_sparkle);
alarm[2] = irandom_range(12, 20);
