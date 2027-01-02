/// @description obj_item_star Step Event

event_inherited();

var _light_frame = floor(image_index);
lighting_update_light_rgb(room_index, light_index, light_colors[_light_frame]);
lighting_update_light_radius(room_index, light_index, light_strengths[_light_frame]);
