/// @description obj_fairy_health Alarm 0 Event - Sparkle

if (db_started || end_reached)
  exit;

instance_create_layer(sparkle_x + irandom_range(-10, 10), sparkle_y + irandom_range(-10, 10), "ObjsHigher_Upper", obj_sparkle);

alarm[0] = sparkle_delay;
