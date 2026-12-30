// Feather disable GM2064

/// @function link_hold_up_item(_inst, [_from], [_play_fanfare], [_alarm])
/// @desc Makes Link hold up an item he just got.
/// @param {Id.Instance} _inst Instance to work on
/// @param {Enum.ITEM_FROM} [_from] Where the item comes from (pot, enemy size, treasure, shop...)
/// @param {Bool} [_play_fanfare] True to play the fanfare
/// @param {Bool} [_alarm] True to stop by himself after a moment
function link_hold_up_item(_inst, _from = ITEM_FROM.TREASURE, _play_fanfare = true, _alarm = true) {
  with (obj_link) {
    link_update_state(LINK_STATE.HOLDING_ITEM);
    item_holding = _inst;
    item_holding.visible = true;
    item_holding.layer = (_inst.class == ITEM_CLASS.TREASURE && _from == ITEM_FROM.SHOP ? global.layer_id_objs_higher_upper : global.layer_id_objs_highest);
    item_holding.from = _from;
    item_holding.floor_level = UPPER;
    item_holding.show_shadow = false;
    item_holding.show_price = false;
    item_holding.get_sound = noone;
    item_holding.Lighting = false;
    item_holding.x = x + 6;
    item_holding.y = y - 19;
    if (_alarm)
      alarm[0] = 92; // How long for the obj to disappear from Link's hands. 92 since that's how long items from treasures spawn so it has to be the same
  }

  if (_play_fanfare)
    audio_play_sound(snd_item_get_fanfare, 1, false);
}
