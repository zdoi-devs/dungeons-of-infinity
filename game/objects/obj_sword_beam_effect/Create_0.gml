/// @description obj_sword_beam_effect Create Event - Rotating lights of the sword beam

event_inherited();

image_speed = 0;
animation_end_destroy = false;

rot_dist = 16;
rot_speed = 45;
rot_dir = 1;
rot_angle = 0;

beam_pos_x = array_create(4, x);
beam_pos_y = array_create(4, y);

beam_color = 0;
beam_sprites[0] = spr_sword_beam_0;
beam_sprites[1] = spr_sword_beam_1;
beam_sprite = beam_sprites[beam_color];

beam_sound_delay = 14;
alarm[0] = 1;
beam_color_delay = 8;
alarm[1] = beam_color_delay;

beam_hit = false;

beam_sound = noone;

vx = 0;
vy = 0;

switch (obj_link.facing) {
  case DIR_UP:
    vy = -travel_speed;
    break;

  case DIR_DOWN:
    vy = travel_speed;
    rot_angle = 180;
    break;

  case DIR_LEFT:
    vx = -travel_speed;
    rot_angle = 90;
    break;

  case DIR_RIGHT:
    vx = travel_speed;
    rot_angle = 90;
    rot_dir = -1;
    break;
}

light_index = lighting_create_light(room_index, x, y, 1.0, [0.7, 0.7, 0.7]);
