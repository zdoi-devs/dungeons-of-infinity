/// @description obj_shop Create Event - Shop: its items, prices and dialogue

tile_w = shop_w / 8;
tile_h = shop_h / 8;

shop_keeper_inst = noone;

items_sold = 0;

floor_level = get_floor_level_id(x, y);
floor_level_str = get_floor_level_string(floor_level);

Slots = shop_get_slot_count();
Inventory = array_create(Slots, noone);

// The other shop types get their shop keeper from the room template
if (shop_type == SHOP_TYPES.VARIOUS) {
  shop_create_shop_keeper();
  shop_create_torches();
}

for (var _slot_index = 0; _slot_index < Slots; _slot_index++)
  shop_create_item(_slot_index);

shop_space_items();

// Set db_init to start the dialogue. The Step event then opens the box and handles the sale when it closes
db_init = false;
db_started = false;
db_script = shop_create_dialogue();
