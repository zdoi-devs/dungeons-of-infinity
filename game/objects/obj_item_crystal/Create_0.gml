/// @description obj_item_crystal Create Event - Crystal dropped by a boss

event_inherited();

room_index = dungeon_get_room_index(obj_link.x, obj_link.y);

r_base = 0.3;
g_base = 0.3;
b_base = 1.3;
color_r = r_base;
color_g = g_base;
color_b = b_base;
light_index = lighting_create_light(room_index, x, y, 0.6, [color_r, color_g, color_b]);

cycle_t = 0;

shadow_offset_y = -1;
