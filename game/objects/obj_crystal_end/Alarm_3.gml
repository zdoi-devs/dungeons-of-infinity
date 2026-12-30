/// @description obj_crystal_end Alarm 3 Event - Sparkles 2

if (!c_visible[2])
  exit;

instance_create_layer(cx[2] + irandom_range(-8, 8), cy[2] - cz[2] - irandom(16), "ObjsHigher_Upper", obj_sparkle);
alarm[3] = irandom_range(12, 20);
