/// @description obj_aghanim_energy_ball Destroy Event

event_inherited();

with (obj_boss_aghanim) {
  if (gravity_ball)
    exit;
}

if (point_in_rectangle(x, y, obj_camera.X, obj_camera.Y, obj_camera.X2, obj_camera.Y2))
  instance_create_layer(x, y, "ObjsHigher_" + get_floor_level_string(floor_level), obj_sword_beam_hit);
