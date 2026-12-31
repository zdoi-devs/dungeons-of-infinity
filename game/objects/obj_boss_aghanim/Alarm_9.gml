/// @description obj_boss_aghanim Alarm 9 Event - Random explosions

// Feather disable GM2064
instance_create_layer(x + irandom_range(-8, 8), y + 4 + irandom_range(-8, 8), effect_layer(UPPER), obj_explosion_large, { floor_level: floor_level });
take_items_explosions--;
if (take_items_explosions <= 0) {
  image_index = 0;
  take_items_show_shield = false;
  take_items_show_bag = false;
  lighting_update_light_visible(room_index, light_index, false);
  inventory_clear_all();
  alarm[10] = 30;
} else {
  alarm[9] = take_items_explosion_delay;
}
