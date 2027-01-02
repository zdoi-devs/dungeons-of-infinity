/// @description obj_link Alarm 0 Event - Holding Item Timer

var _from_any_store = from_any_store(item_holding.from);

var _get_dialogue = item_get_dialogue_class(item_holding.class) && !from_any_store(item_holding.from);

if (_get_dialogue)
  item_get_dialogue(item_holding.class, item_holding.Index, item_holding.Amount);

var _item_got = (item_holding.class == ITEM_CLASS.TREASURE || item_get(item_holding.class, item_holding.Index, item_holding.Amount));

if (_from_any_store) {
  curse_check_task(CURSE_TASKS.BUY);
}

if (_item_got) {
  curse_get_item_uncurse_msg(item_holding.class, item_holding.Index);
} else {
  if (item_holding.class != ITEM_CLASS.RUPEE) {
    // If there's no inventory space, then drop it behind Link
    var _drop_pos = item_drop_pos();
    var _dropped_item_inst = item_drop(_drop_pos[0], _drop_pos[1], item_holding.class, item_holding.Index, item_holding.Amount, item_holding.from);
    _dropped_item_inst.get_show_dialogue = false;
    if (_from_any_store)
      _dropped_item_inst.shop_item = false;
  }
}

if (_from_any_store || item_holding.from == ITEM_FROM.WISH_POND) {
  treasure_limiter_update(item_holding.class, false);
}

instance_destroy(item_holding);

item_holding = noone;

if (!instance_exists(obj_dialogue_box)) {
  link_update_state(LINK_STATE.STANDING);
  global.paused = false;
}

link_update_sprites();
