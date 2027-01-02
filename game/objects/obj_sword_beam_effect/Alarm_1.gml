/// @description obj_sword_beam_effect Alarm 1 Event - Swap the beam color

beam_color = beam_color ^^ 1;
beam_sprite = beam_sprites[beam_color];
alarm[1] = beam_color_delay;
