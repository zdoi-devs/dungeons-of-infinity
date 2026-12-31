/// @description obj_msg_box Draw GUI Event

draw_set_color(c_grey);
draw_rectangle(box_x, box_y, box_x + box_w - 1, box_y + box_h - 1, false);

draw_set_color(c_white);
draw_set_font(fnt_header);

draw_text(box_x + ((box_w - msg_width) / 2), box_y + 25, msg);
