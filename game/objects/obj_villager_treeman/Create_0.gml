/// @description obj_villager_treeman Create Event - Man who was turned into a tree

event_inherited();

transform_init = false;
transform = false;
transformed = false;
transform_flash = false;
transform_flash_colors = [KNOCKBACK_RED, KNOCKBACK_GREEN, KNOCKBACK_BLUE, KNOCKBACK_BRIGHT, KNOCKBACK_INVERT];
transform_flash_color = 0;
transform_sound_id = 0;

beam_sound_delay = 14;
play_sound = true;
item_holding = ITEM_CLASS.MEDALLION;
dialogue_skip_once = false;
obj_set_image_speed(0);
