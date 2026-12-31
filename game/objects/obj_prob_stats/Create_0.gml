/// @description obj_prob_stats Create Event - Shows how often each item appears (debug)

counts = array_create(ITEM_CLASSES, 0);
percents = array_create(ITEM_CLASSES, 0);
from = ITEM_FROM.POT;
reset = false;

calculate = false;
calculating = false;

visible = false;

total = 0;

update_delay = 30;
alarm[0] = update_delay;
