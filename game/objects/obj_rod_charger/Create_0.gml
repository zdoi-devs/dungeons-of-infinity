/// @description obj_rod_charger Create Event - Machine that charges rods with magic

state = ROD_CHARGER_STATE.IDLE;
rod_index = 3;
rod_inserted = false;

magic_cost = 4;
charge_delay = 13;
fill_error = false;
can_add_shot = true;

charge_color = 0;
charge_colors = [KNOCKBACK_INVERT, KNOCKBACK_BRIGHT, KNOCKBACK_GREYSCALE];

base_light_radius = 0.75;
light_radius = base_light_radius;
light_index = lighting_create_light(room_index, x, y + 1, light_radius, [0.4, 0.4, 1.1]);
light_frame = 0;
