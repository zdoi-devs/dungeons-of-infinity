/// @description obj_bomb_explosion Step Event

with (explosion_light_inst) {
  if (global.paused)
    obj_pause();
}

PAUSE_OBJ;

if (image_index > 5)
  exit;

// enemies

ds_list_clear(collision_list);
if (global.alttp_hitbox) {
  var _blast_box = [floor(x) - ALTTP_BLAST_SIZE_ENEMIES, floor(y) - ALTTP_BLAST_SIZE_ENEMIES,
    floor(x) + ALTTP_BLAST_SIZE_ENEMIES, floor(y) + ALTTP_BLAST_SIZE_ENEMIES];
  obj_collision_hit_box_list(collision_list, _blast_box, obj_enemy, floor_level);
} else {
  obj_collision_circle_list(collision_list, x, y, blast_radius_enemies, obj_enemy, floor_level);
}
var _enemies = ds_list_size(collision_list);
if (_enemies > 0) {
  for (var _enemy_index = 0; _enemy_index < _enemies; _enemy_index++) {
    var _enemy_inst = collision_list[| _enemy_index];
    enemy_link_weapon_hit(LINK_WEAPON_CLASS.BOMB, 0, _enemy_inst, x, y, point_direction(x, y, _enemy_inst.x, _enemy_inst.y));
  }
}

// Link
if (global.alttp_bombs)
  bomb_check_link_blast(floor_level, max_damage);
else
  bomb_check_link_damage(floor_level,, max_damage);

if (obj_link.state == LINK_STATE.DEAD)
  exit;

// Pickup Objs
pickup_obj_check_explosions(x, y, floor_level, blast_radius_pickup_objs, collision_list);

if (image_index > 3 && !exploded_curtains) {
  obj_collision_circle_list(collision_list, x, y, blast_radius_doors, obj_curtain, floor_level);
  var _curtains = ds_list_size(collision_list);
  if (_curtains > 0) {
    for (var _curtain_index = 0; _curtain_index < _curtains; _curtain_index++) {
      var _curtain_inst = collision_list[| _curtain_index];

      if (_curtain_inst != noone)
        curtain_reveal(_curtain_inst);
    }
  }

  exploded_curtains = true;
}

if (image_index > 4 && !exploded_doors) { // Check a bit later in the animation for doors, otherwise they blow up too quick

  if (global.level.Index == DUNGEON_LEVEL.START) {
    // Check for castle wall hidden door
    var _castle_door = collision_circle(x, y, blast_radius_doors, obj_castle_wall_door, false, true);
    if (_castle_door != noone) {
      _castle_door.opened = true;
    }
  } else {
    // Check for hidden doors
    obj_collision_circle_list(collision_list, x, y, blast_radius_doors, obj_door, floor_level);
    var _doors = ds_list_size(collision_list);

    var _secret_door = false;

    if (_doors > 0) {
      for (var _door_index = 0; _door_index < _doors; _door_index++) {
        var _door_inst = collision_list[| _door_index];

        if (_door_inst.Status == DOOR_STATUS.SECRET_CLOSED && (_door_inst.secret_type == SECRET_DOOR.CRACK || _door_inst.secret_type == SECRET_DOOR.BLANK)) {
          door_open_secret_door(_door_inst);

          with (_door_inst) {
            var _light_inst = instance_place(x, y, obj_wall_light);
            if (_light_inst != noone) {
              instance_destroy(_light_inst);
            }
          }

          _secret_door = true;
        }
      }

      if (_secret_door)
        sound_restart(SND_SECRET);
    }
  }

  exploded_doors = true;
}
