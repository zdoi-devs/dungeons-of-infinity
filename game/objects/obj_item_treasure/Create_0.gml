/// @description obj_item_treasure Create Event - Small treasure chest

event_inherited();

if (!variable_instance_exists(id, "from"))
  from = ITEM_FROM.TREASURE;
if (!variable_instance_exists(id, "contents_from"))
  contents_from = ITEM_FROM.TREASURE;

contents_obj = RANDOM_ITEM;

in_section = false;

is_switch_treasure = false;

visible = true;

get_when_link_collides = false;
get_sound = noone;

wall_inst = noone;

shadow_spr = spr_empty_mask;
