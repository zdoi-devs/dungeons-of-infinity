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
