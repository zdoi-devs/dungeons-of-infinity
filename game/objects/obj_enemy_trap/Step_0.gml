/// @description obj_enemy_trap Step Event

if (obj_camera.room_transition != DIR_NONE)
  exit;

ds_list_clear(enemy_list);
var _enemies_in_room = collision_rectangle_list(x, y, X2, Y2, obj_enemy, false, true, enemy_list, false);
var _enemy_destroys_in_room = collision_rectangle(x, y, X2, Y2, obj_enemy_destroy, false, true);
var _ice_shards_in_room = collision_rectangle(x, y, X2, Y2, obj_ice_shard, false, true);
var _poofs_in_room = collision_rectangle(x, y, X2, Y2, obj_poof, false, true);

// Delete enemies from list that don't need to be destroyed
var _no_more_enemies = true;
for (var i = 0; i < _enemies_in_room; i++) {
  var _inst = enemy_list[| i];
  if (_inst != noone) {
    var _obj_index = _inst.object_index;
    if (enemy_good_for_special_attack(_obj_index)) {
      _no_more_enemies = false;
      break;
    }
  }
}

if (_no_more_enemies && _enemy_destroys_in_room == noone && _ice_shards_in_room == noone && _poofs_in_room == noone) {
  var _doors_opened = false;
  with (obj_door) {
    if (room_index == global.current_room_index && Status == DOOR_STATUS.CLOSED) {
      open = true;
      _doors_opened = true;
    }
  }

  if (_doors_opened)
    sound_play(SND_SECRET);

  instance_destroy(id);
}
