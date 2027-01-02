/// @description obj_wall Draw Event

draw_sprite_ext(floor_level == UPPER ? spr_wall_mask : (floor_level == LOWER ? spr_wall_mask_lower : spr_wall_mask_upper_lower), 0, x, y, image_xscale, image_yscale, 0, c_white, 1);

draw_text(obj_center_x(), obj_center_y(), string(block_items));
