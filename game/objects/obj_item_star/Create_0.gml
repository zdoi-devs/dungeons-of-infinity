/// @description obj_item_star Create Event - Star that makes Link invincible

event_inherited();

floor_level = get_floor_level_id(x, y);
shadow_offset_y = -2;

light_colors = [[1.0, 0.8, 0.2], [1.1, 0.9, 0.3], [1.2, 1.0, 0.4], [1.1, 0.9, 0.3], [1.0, 0.8, 0.2], [0.9, 0.7, 0.1], [0.8, 0.6, 0.0], [0.9, 0.7, 0.1]];
light_strengths = [0.5, 0.51, 0.52, 0.51, 0.5, 0.49, 0.48, 0.449];
light_index = lighting_create_light(room_index, obj_center_x(), obj_center_y(), light_strengths[0], light_colors[0]);

enemies_in_room = 0;
