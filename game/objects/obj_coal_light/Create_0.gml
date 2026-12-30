/// @description obj_coal_light Create Event - Flickering light of glowing coal

light_index = lighting_create_light(room_index, x, y, light_strength, [color_r, color_g, color_b]);

light_flicker_dist = 0;
light_flicker_dir = 1;
light_flicker_len_max = 0.25;
light_flicker_len_target = random_range(0.01, light_flicker_len_max);
