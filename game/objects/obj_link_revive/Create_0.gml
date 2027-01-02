/// @description obj_link_revive Create Event - Fairy lights while the Pendant of Revival saves Link

image_speed = 0;
global.link_dead = false;

rot_dist = 16;
rot_speed = 45;
rot_dir = 1;
rot_angle = 0;

beam_pos_x = array_create(4, 0);
beam_pos_y = array_create(4, 0);

beam_color = 0;
beam_sprites[0] = spr_sword_beam_0;
beam_sprites[1] = spr_sword_beam_1;
beam_sprite = beam_sprites[beam_color];

beam_sound_delay = 14;
alarm[0] = 1;
beam_color_delay = 8;
alarm[1] = beam_color_delay;
