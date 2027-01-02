/// @description obj_boss_armos_explosion Create Event - Explosion of a defeated Armos Knight

travel_speed = 1 / 3;

x_tl = x - 8;
y_tl = y - 8;
vx_tl = -travel_speed;
vy_tl = -travel_speed;

x_tr = x + 8;
y_tr = y - 8;
vx_tr = travel_speed;
vy_tr = -travel_speed;

x_bl = x - 8;
y_bl = y + 8;
vx_bl = -travel_speed;
vy_bl = travel_speed;

x_br = x + 8;
y_br = y + 8;
vx_br = travel_speed;
vy_br = travel_speed;

colors = array_create(0);
array_insert(colors, 0, KNOCKBACK_BLUE, KNOCKBACK_BLUE, KNOCKBACK_RED, KNOCKBACK_RED, KNOCKBACK_INVERT, KNOCKBACK_INVERT, KNOCKBACK_BLUE, KNOCKBACK_BLUE, KNOCKBACK_BRIGHT, KNOCKBACK_BRIGHT, KNOCKBACK_BLUE, KNOCKBACK_BLUE, KNOCKBACK_RED, KNOCKBACK_RED, KNOCKBACK_INVERT, KNOCKBACK_INVERT, KNOCKBACK_BLUE, KNOCKBACK_BLUE, KNOCKBACK_BRIGHT, KNOCKBACK_BRIGHT);
color_frame = 0;

// What is like in A Link to the Past
alttp_visuals = obj_boss_armos_c.alttp_visuals;
frame = 0;
is_red = (obj_boss_armos_c.armos_left == 1 && obj_boss_armos_c.last_armos_inst != noone);
middle_x = round(x + 1); // It is created in the middle of the collision mask, which is a bit off that of the knight
middle_y = round(y - 2);
if (alttp_visuals)
  image_speed = 0;
