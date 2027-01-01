/// @description obj_wall Create Event - Parent of everything that blocks movement

floor_level = UPPER; // don't use get_floor_level_id(x, y) here, see wall_obj_create();

Position = DIR_NONE;

shop_inst = noone;

block_link = true;
block_link_carry = true;
block_enemies = true;
block_projectiles = true;
block_items = true;

tile_gid = 0;

prisoner_inst = noone; // For walls below prisons, some may have a prisoner, this keeps the inst id fo when Link collides with prison and wants to talk

moved = false;
move_x = 0;
move_y = 0;
move_start = false;
move_dist = 0;

is_hidden_obj = false;

is_switch_block = false;
switch_block_inst = noone;

is_enemy = false;
is_npc = false;
is_door_entrance = false;
is_stairs = false;
is_hole = false;

allowed_dir = DIR_ALL;
