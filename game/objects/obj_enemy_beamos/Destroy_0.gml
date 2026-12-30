/// @description obj_enemy_beamos Destroy Event

event_inherited();

beamos_destroy_laser_lights();
lighting_destroy_light(room_index, eye_light);

if (instance_exists(wall_inst))
  instance_destroy(wall_inst);
