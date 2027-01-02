/// @description obj_bush End Step Event

switch (state) {
  case PICKUP_OBJ_STATE.DESTROYED:

    if (!sound_is_playing(SND_CURTAIN))
      sound_play(SND_CURTAIN);

    pickup_obj_reveal_contents();

    var _inst = instance_create_layer(obj_center_x(), obj_center_y() - 8, "ObjsHigher_Upper", obj_bush_destroy);
    _inst.sprite_index = asset_get_index("spr_bush_destroy_" + string(Index));

    instance_destroy(id);

    break;
}
