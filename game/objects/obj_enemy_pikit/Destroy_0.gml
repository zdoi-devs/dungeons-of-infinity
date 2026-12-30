/// @description obj_enemy_pikit Destroy Event

event_inherited();

// Destroy item if tongue is still holding on to it while starting a room transition
with (tongue_inst) {
  if (item_grabbed && instance_exists(item_inst)) {
    other.swallowed_item_class = item_inst.class;
    other.swallowed_item_index = item_inst.Index;
    other.swallowed_item_amount = item_inst.Amount;
    instance_destroy(item_inst);
  }
}
