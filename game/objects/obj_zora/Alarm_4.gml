/// @description obj_zora Alarm 4 Event - Give the prize

var _item_inst = item_spawn(prize_class, x, y, ITEM_FROM.ZORA, ITEM_SPAWN_TYPE.DROP_ZORA, floor_level, false);
with (_item_inst) {
  switch (global.item_data[other.prize_class].Type) {
    case ITEM_TYPE.INV_BOOL:
    case ITEM_TYPE.PICKUP:
    case ITEM_TYPE.INV_STK:
    case ITEM_TYPE.INV_NO_STK:
    case ITEM_TYPE.INV_CHRG:
      Amount = other.gem_prize.Amount;
      var _index = other.prize_index;
      if (other.prize_class == ITEM_CLASS.RUPEE)
        _index = rupee_get_index(Amount);
      item_set_index(_index);
      setup = false;
      break;
  }

  layer = layer_get_id("Objs_" + get_floor_level_string(other.floor_level));
}

image_index = 2;
audio_play_sound(snd_boss_hit, 1, false);

alarm[5] = 40;
