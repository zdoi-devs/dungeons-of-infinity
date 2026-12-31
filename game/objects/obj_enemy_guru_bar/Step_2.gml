/// @description obj_enemy_guru_bar End Step Event

if (destroy_gurus) {
  for (var i = 0; i < guru_count; i++) {
    var _guru = guru_inst[i];
    if (!instance_exists(_guru))
      continue;
    var _poof_sound = !instance_exists(obj_fire_ice_tower) && !instance_exists(obj_poof);
    instance_create_layer(_guru.x, _guru.y, "ObjsHigher_Upper", _poof_sound ? obj_poof : obj_poof_no_sound);
    instance_destroy(_guru.id);
  }
  guru_inst = [];
  guru_count = 0;

  destroy_gurus = false;
  gurus_destroyed = true;
}
