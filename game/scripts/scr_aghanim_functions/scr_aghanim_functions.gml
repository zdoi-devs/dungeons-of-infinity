/// @function aghanim_drop_bomb(_x, _y)
/// @desc Drops a live red bomb from the air at the given position.
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
function aghanim_drop_bomb(_x, _y) {
  var _bomb_inst = instance_create_layer(_x, _y, "Objs_Upper", obj_bomb);
  with (_bomb_inst) {
    z = 48;
    vz = -0.5;
    state = PICKUP_OBJ_STATE.TRAVELLING;
    red = true;
    obj_set_y(y);
    alarm[0] = 55;
  }

  var _poof_inst = instance_create_layer(_x, _y - 32, effect_layer(UPPER), obj_poof_no_sound);

  audio_play_sound(snd_sword_beam, 1, false);

  audio_play_sound(snd_fall, 1, false);
}

/// @function aghanim_take_items()
/// @desc Makes Aghanim grab Link's items during his intro in the final fight.
/// @return {Bool} True while Aghanim is taking the items
function aghanim_take_items() {
  if (global.level.Index == DUNGEON_LEVEL.AGHANIM2) { // Once AGhanim grabs items, don't draw shield. Shield form inventory will eventually be destroyed, so this only applies during the taking phase
    with (obj_boss_aghanim) {
      if (intro && take_items && take_items_show_bag) {
        return true;
      }
    }
  }

  return false;
}
