/// @description obj_link_death Alarm 10 Event - Sparkles

instance_create_depth(obj_link.x + irandom_range(-2, 8), pendant_ani_y + irandom_range(-10, -2), depth - 40, obj_sparkle);
if (pendant_ani)
  alarm[10] = 15;
