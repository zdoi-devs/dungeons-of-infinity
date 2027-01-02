/// @description obj_button Create Event - Clickable button, with a text, a sprite or a check box

mouse_over = false;
clicked_l = false;
clicked_r = false;

W = 0;
H = 0;

visible = true;
active = false;
checkbox = false;
chk_status = false;
color = make_color_rgb(30, 60, 120);
text = "";
text_color_default = make_color_rgb(180, 180, 180);
text_color_active = make_color_rgb(250, 250, 0);
font = noone;
button_sprite = noone;
button_sprite_index = 0;
image_speed = 0;

msg_box_button = false;
