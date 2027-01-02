/// @description obj_shop_keeper Create Event - Shop keeper of a dungeon shop

visible = false; // Visible set to false so DepthDrawObjs can sort and draw everything manually

floor_level = get_floor_level_id(x, y);

shop_inst = noone;

sign_y = y + 24;

sold_out = false;
