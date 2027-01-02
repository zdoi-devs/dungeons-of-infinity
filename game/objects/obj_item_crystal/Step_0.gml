/// @description obj_item_crystal Step Event

event_inherited();

lighting_update_light_pos(room_index, light_index, x, y - 4);

cycle_t = (cycle_t + 6) mod 360;
color_r = r_base + (dsin(cycle_t) * .1);
color_g = g_base + (dsin(cycle_t) * .1);
color_b = b_base + (dsin(cycle_t) * .3);
lighting_update_light_rgb(room_index, light_index, [color_r, color_g, color_b]);
