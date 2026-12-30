/// @description obj_sword Alarm 1 Event - Sparkles of the spin attack

var _s = instance_create_depth(obj_link.x, obj_link.y - 6, depth_in_front_of_link, obj_sparkle2);
_s.x += lengthdir_x(24, sword_spin_sparkle_dir);
_s.y += lengthdir_y(24, sword_spin_sparkle_dir);

alarm[1] = sword_spin_sparkle_delay;
