/// @description obj_mine_cart_action Step Event

if (global.paused && action == "Spawn" && alarm[0] > 0)
  alarm[0]++;
