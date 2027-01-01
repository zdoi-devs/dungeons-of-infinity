/// @description obj_enemy_helmasaur Draw Event

enemy_pixel_render();

// The second image of these sprites is 1 pixel too high. In A Link to the Past, the shadow stays in place
var _is_sideways = (sprite_index == spr_enemy_helmasaur_left || sprite_index == spr_enemy_helmasaur_right);
var _offset_y = (alttp_visuals && _is_sideways && floor(image_index) == 1 ? 1 : 0);
draw_sprite_ext(sprite_index, image_index, x, y + _offset_y, image_xscale, image_yscale, image_angle, image_blend,
  image_alpha);

shader_reset();

obj_draw_in_water();
