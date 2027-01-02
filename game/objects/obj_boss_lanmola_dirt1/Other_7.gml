/// @description obj_boss_lanmola_dirt1 Animation End Event

var _inst = instance_create_layer(x, y, layer, obj_boss_lanmola_dirt2);
_inst.section_index = section_index;
if (alttp_visuals) {
  // One rumble for both parts, so let it continue
  _inst.sound = sound;
  sound = noone;
}
instance_destroy(id);
