/// @description obj_enemy_pikit_tongue Alarm 1 Event - Swallow the stolen item

with (item_inst) {
  other.parent_inst.swallowed_item_class = class;
  other.parent_inst.swallowed_item_index = Index;
  other.parent_inst.swallowed_item_amount = Amount;
}
instance_destroy(item_inst);
instance_destroy(id);
