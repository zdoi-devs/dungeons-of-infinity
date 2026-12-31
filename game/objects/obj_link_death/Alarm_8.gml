/// @description obj_link_death Alarm 8 Event - Break the pendant

var _explosion = instance_create_depth(obj_link.x + 3, pendant_ani_y - 7, depth - 20, obj_pot_explosion);
_explosion.palette_index = 0;
audio_play_sound(snd_pot_shatter, 1, false);
pendant_ani = false;
inventory_delete_item_index(ITEM_CLASS.PENDANT, PENDANT.REVIVAL);
alarm[9] = 80;
