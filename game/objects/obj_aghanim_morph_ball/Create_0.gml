/// @description obj_aghanim_morph_ball Create Event - Ball Aghanim turns into to move to another spot

travel_speed = 4;
vx = 0;
vy = 0;

move = false;

var _angle = point_direction(x, y, move_x, move_y);
vx = lengthdir_x(travel_speed, _angle);
vy = lengthdir_y(travel_speed, _angle);

morph_to = true;
morph_from = false;
morph_ani_delay = 5;
alarm[0] = morph_ani_delay;

last_image_speed = 1;
