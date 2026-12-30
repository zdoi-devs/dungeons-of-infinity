/// @description obj_enemy_bari End Step Event

lighting_update_light_visible(room_index, light_index, sprite_index == spr_enemy_bari_shock);
lighting_update_light_radius(room_index, light_index, 0.7 + random_range(-0.1, 0.1));
lighting_update_light_pos(room_index, light_index, x, y);
