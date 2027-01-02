/// @description obj_torch Create Event - Torch Link can light, which can act as a switch

event_inherited();

wall_inst = wall_obj_create("Objs_" + floor_level_str, x, y, 2, 2);

// With the ALttP Lighting option, torches that are usually lit start unlit, except in rooms where they never go out
is_usually_lit = lit;
uses_alttp_lighting = global.alttp_lighting;
is_always_lit = (uses_alttp_lighting && global.level.Rooms[room_index].is_always_lit);
if (uses_alttp_lighting)
  lit = is_always_lit;
if (is_always_lit)
  global.level.Rooms[room_index].lasting_torch_count++;

light_max_rgb = 0.5;
light_max_r = light_max_rgb;
light_max_g = light_max_rgb;
light_max_b = light_max_rgb;

light_r = lit ? light_max_r : 0;
light_g = lit ? light_max_g : 0;
light_b = lit ? light_max_b : 0;

light_strength_max = 1.8;
light_strength = (lit ? light_strength_max : 0);
light_index = lighting_create_light(room_index, x + 8, y + 8, light_strength, [light_max_r, light_max_g, light_max_b], lit);

light_flicker_dist = 0;
light_flicker_dir = 1;
light_flicker_len_max = 0.15;
light_flicker_len_target = random_range(0.01, light_flicker_len_max);

Lighting = false;

is_switch = false;
group_index = 0;

last_image_speed = image_speed;

sprite_index = (lit ? spr_torch_lit : spr_torch);
