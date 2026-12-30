/// @description obj_wall_light Create Event - Light on a wall

torches_spr_x = x;
torches_spr_y = y;
torches_img_index = 0;

var _r = 0.65;
var _g = 0.65;
var _b = 0.65;

light_strength = 2.25;
light_index = -1;

switch (Location) {
  case DIR_TOP:
    sprite_index = Status ? spr_wall_light_t_back : spr_wall_light_t_off;
    torches_spr = spr_wall_light_t_torches;
    if (Status)
      light_index = lighting_create_light(room_index, x + 16, y - 8, light_strength, [_r, _g, _b]);
    torches_spr_x = x + 8;
    break;
  case DIR_BOTTOM:
    sprite_index = Status ? spr_wall_light_b_back : spr_wall_light_b_off;
    torches_spr = spr_wall_light_b_torches;
    if (Status)
      light_index = lighting_create_light(room_index, x + 16, y + 24, light_strength, [_r, _g, _b]);
    torches_spr_x = x + 8;
    break;
  case DIR_LEFT:
    sprite_index = Status ? spr_wall_light_l_back : spr_wall_light_l_off;
    torches_spr = spr_wall_light_l_torches;
    if (Status)
      light_index = lighting_create_light(room_index, x - 8, y + 16, light_strength, [_r, _g, _b]);
    torches_spr_y = y + 8;
    break;
  case DIR_RIGHT:
    sprite_index = Status ? spr_wall_light_r_back : spr_wall_light_r_off;
    torches_spr = spr_wall_light_r_torches;
    if (Status)
      light_index = lighting_create_light(room_index, x + 24, y + 16, light_strength, [_r, _g, _b]);
    torches_spr_y = y + 8;
    break;
}

palette_index = global.level.Index;

last_image_speed = image_speed;

if (Status)
  alarm[0] = 8;
