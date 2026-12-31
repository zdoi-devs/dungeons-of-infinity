/// @description obj_enemy Destroy Event

if (ds_exists(collided_wall_list, ds_type_list))
  ds_list_destroy(collided_wall_list);
lighting_destroy_light(room_index, light_index);
