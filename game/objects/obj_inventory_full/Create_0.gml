/// @description obj_inventory_full Create Event - Bubble that tells Link he cannot carry an item

item_inst = noone;

W = 46;
h_min = 20;
H = h_min;
y_offset = 42;

X = obj_link.x - floor(W / 2);
Y = obj_link.y - y_offset;

maxed_out = false;
can_consume = false;
pickup = false;
