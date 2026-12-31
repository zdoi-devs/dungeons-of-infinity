/// @description obj_item Create Event - Parent of all items: spawning, moving and despawning

visible = false; // All children object should have visible set to false so DepthDrawObjs can sort and draw everything manually
// If objects doesn't get sorted by DepthDrawObjs, manually set visible back to true

if (!variable_instance_exists(id, "floor_level"))
  floor_level = get_floor_level_id(x, y);
floor_level_str = get_floor_level_string(floor_level);

room_index = dungeon_get_room_index(x, y);

Name = "";
info = text_get("item.info.unavailable");
Index = 0;

y_base = y;

vx = 0;
vy = 0;
vz = 0;
z = 0;
z_end = 1000;
g = 0;

class = item_class_from_obj_index(object_index);

spawning = false;
spawn_animation_init = false;
spawn_animation = false;
spawn_animation_finish = false;

spawn_type = ITEM_SPAWN_TYPE.NONE;
spawn_bounces = 0;
spawn_pause = 0;
spawn_pause_count = 0;

alpha = 1;

Amount = 1;
show_amount = true;

amount_offset_x = item_amount_offset_x(class);

price = 0;
price_max = 0;
price_modified = price;
price_coupon_applied = false;
price_color = c_white;
show_price = false;
shop_item = false;

shadow_spr = spr_shadow_large;
shadow_offset_x = 0;
shadow_offset_y = 0;
show_shadow = true;

Lighting = true;

palette = false;
palette_spr = noone;
palette_index = 0;

get_when_link_collides = true;
get_allowed = false;
get_sound = SND_KEY_GET;
get_show_dialogue = true;

inventory_spr = sprite_index;

collided_wall_list = ds_list_create();
wall_collide_x = false;
wall_collide_y = false;

can_pickup = false;

in_water = false;
in_water_spr_w = 18;
in_water_spr_x_offset = 0;
in_water_spr_y_offset = -4;

setup = false;
