/// @description obj_dwarf_worker Step Event

PAUSE_OBJ;

if (!spark && image_index >= 3 && image_index < 5) {
  // Feather disable once GM2064
  instance_create_layer(x + 22 - (flip ? 44 : 0), y + 14, "ObjsHigher_" + floor_level_str, obj_wall_hit, { play_sound: distance_to_object(obj_link) < 220 });
  spark = true;
}

if (!pause && image_index >= 6) {
  obj_set_image_speed(0);
  alarm[0] = irandom_range(1, 10);
  pause = true;
}
