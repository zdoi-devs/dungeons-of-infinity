/// @description obj_powder Step Event

// Feather disable GM2064
if (transformed)
  exit;

var _inst = instance_place(x, y, obj_villager_treeman);
if (_inst != noone) {
  if (!global.paused && !_inst.transform && !_inst.transformed) {
    _inst.transform_init = true;
  }
  transformed = true;
  exit;
}

if (image_index >= 6) {
  _inst = instance_place(x, y, obj_enemy);
  if (_inst != noone) {
    with (_inst) {
      // Skip bosses
      if (enemy_is_boss(object_index))
        exit;

      // Skip certain enemies
      switch (object_index) {
        case obj_enemy_wallmaster:
          exit;
      }

      if (enemy_link_weapon_hit(LINK_WEAPON_CLASS.TRANSFORM, 0, _inst, x, y, 0)) {
        instance_create_layer(obj_center_x(), obj_center_y(), "ObjsHigher_" + get_floor_level_string(floor_level), obj_poof);
        instance_destroy(id);

        var _layer = "Objs_" + get_floor_level_string(floor_level);

        switch (object_index) {
          case obj_enemy_bubble:
            instance_create_layer(x, y_base, _layer, obj_item_fairy, { from: ITEM_FROM.POT });
            break;

          case obj_enemy_rat:
            item_explosion(x, y_base, floor_level, ITEM_FROM.ENEMY,, 1,, item_holding);
            break;

          default:
            var _floor_level = get_floor_level_id(x, y_base - 4);
            var _rat_inst = instance_create_layer(x, y_base - 4, _layer, obj_enemy_rat, { floor_level: _floor_level,
              item_holding: item_holding,
              section_id: section_id,
              room_index: room_index });
            with (_rat_inst) {
              enemy_update_state(ENEMY_STATE.STANDING);
            }
            break;
        }
      }
    }
    transformed = true;
  }
}
