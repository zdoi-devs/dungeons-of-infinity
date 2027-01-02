/// @description obj_sword Create Event - Link's sword while he swings, holds or spins it

sprite_index = asset_get_index("spr_sword" + string(global.inventory.ItemData[ITEM_CLASS.SWORD].Index));

image_speed = 0;

depth_behind_link = obj_link.depth + 5;
depth_in_front_of_link = obj_link.depth - 5;

sparkle_delay = 5;
if (sword_level(SWORDS.LONG))
  alarm[0] = sparkle_delay;
create_sparkle = false;

floor_level = obj_link.floor_level;

collided_obj_list = ds_list_create();

strike_x = 0;
strike_y = 0;

star_collision_radius = 22 + global.inventory.ItemData[ITEM_CLASS.SWORD].Index;
star_collision_x = 0;
star_collision_y = 0;

ready_spark = true;

obj_link.sword_charge_allowed = true;

sword_spin_sparkle_delay = 1;
sword_spin_sparkle_speed = 22;

switch (obj_link.facing) {
  case DIR_DOWN:
    sword_spin_sparkle_dir = 240;
    break;
  case DIR_UP:
    sword_spin_sparkle_dir = 60;
    break;
  case DIR_RIGHT:
    sword_spin_sparkle_dir = 330;
    break;
  case DIR_LEFT:
    sword_spin_sparkle_dir = 150;
    break;
}
