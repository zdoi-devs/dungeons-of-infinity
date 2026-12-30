/// @description obj_prob_stats Alarm 0 Event - Update the percentages

for (var i = 0; i < ITEM_CLASSES; i++) {
  if (counts[i] > 0) {
    percents[i] = round((counts[i] / total) * 10000);
  }
}

alarm[0] = update_delay;
