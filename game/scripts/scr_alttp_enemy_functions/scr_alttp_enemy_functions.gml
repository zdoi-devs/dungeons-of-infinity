/// @function alttp_enemies_load()
/// @desc Reads what is turned on for each enemy of global.alttp_enemies. options.ini has to be open.
function alttp_enemies_load() {
  for (var i = 0; i < array_length(global.alttp_enemies); i++) {
    var _enemy = global.alttp_enemies[i];
    for (var j = 0; j < array_length(global.alttp_enemy_fields); j++) {
      var _field = global.alttp_enemy_fields[j];
      if (variable_struct_exists(_enemy, _field))
        _enemy[$ _field] = ini_read_real("Preferences", _enemy.key + global.alttp_enemy_key_ends[j], 0) == 1;
    }
  }
}

/// @function alttp_enemies_save()
/// @desc Writes what is turned on for each enemy of global.alttp_enemies. options.ini has to be open.
function alttp_enemies_save() {
  for (var i = 0; i < array_length(global.alttp_enemies); i++) {
    var _enemy = global.alttp_enemies[i];
    for (var j = 0; j < array_length(global.alttp_enemy_fields); j++) {
      var _field = global.alttp_enemy_fields[j];
      if (variable_struct_exists(_enemy, _field))
        ini_write_real("Preferences", _enemy.key + global.alttp_enemy_key_ends[j], _enemy[$ _field] ? 1 : 0);
    }
  }
}

/// @function alttp_enemies_update_visuals()
/// @desc Gives the enemies of the current room the looks that are turned on. Enemies of other rooms are deactivated,
/// so call this again when Link enters one.
function alttp_enemies_update_visuals() {
  for (var i = 0; i < array_length(global.alttp_enemies); i++) {
    var _enemy = global.alttp_enemies[i];
    if (!variable_struct_exists(_enemy, "visuals"))
      continue;

    with (global.alttp_enemy_objects[i]) {
      if (alttp_visuals != _enemy.visuals) {
        alttp_visuals = _enemy.visuals;
        enemy_update_alttp_visuals();
      }
    }
  }
}
