/// @description obj_coal Create Event - Glowing coal in the mines

// Feather disable GM2064
var _light_str = (W >= H ? W / 20 : H / 20);
instance_create_layer(x + (W / 2), y + (H / 2), layer, obj_coal_light, { room_index: room_index, color_r: 1.0, color_g: 0.2, color_b: 0.0, light_strength: _light_str });
last_image_speed = image_speed;
