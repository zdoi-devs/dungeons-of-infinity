/// @description obj_shop_keeper Step Event

if (!sold_out && shop_inst.items_sold == shop_inst.Slots && obj_link.state != LINK_STATE.HOLDING_ITEM)
  sold_out = true;
