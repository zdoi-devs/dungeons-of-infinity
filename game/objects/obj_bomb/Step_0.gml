/// @description obj_bomb Step Event

PAUSE_OBJ;
Index = floor(image_index);

event_inherited();

if (red && image_index < 1)
  image_index = 1;
