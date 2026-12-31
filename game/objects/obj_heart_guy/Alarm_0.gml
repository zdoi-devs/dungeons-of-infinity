/// @description obj_heart_guy Alarm 0 Event - Take the health or magic

switch (Type) {
  case 1: // Hearts
    var _inv_health = global.inventory.ItemData[ITEM_CLASS.HEART];
    var _remove_health = _inv_health.Amount * 0.75;
    health_add(-_remove_health);
    break;
  case 2: // Magic
    if (!cheat_on("Cheat_Inf_Magic"))
      global.inventory.ItemData[ITEM_CLASS.MAGIC].Amount = 0;
    break;
}

item_spawn(ITEM_CLASS.RUPEE, x, y - 2 - z, ITEM_FROM.TREASURE, ITEM_SPAWN_TYPE.FLOAT, floor_level);
audio_play_sound(snd_item_get_fanfare, 1, false);
instance_destroy(id);
