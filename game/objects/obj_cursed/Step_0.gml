/// @description obj_cursed Step Event

if (db_init) {
  global.db_inst = instance_create_layer(0, 0, "System", obj_dialogue_box);

  global.db_inst.script = db_script;
  db_init = false;
  db_started = true;
}

if (db_started && alarm[0] == -1) {
  if (!instance_exists(global.db_inst)) {
    switch (global.curse_effect) {
      case CURSE_EFFECTS.HEALTH_DRAIN:
        obj_link.alarm[3] = global.curse_health_drain_delay;
        break;
      case CURSE_EFFECTS.ATTACK_REDUCED:
      case CURSE_EFFECTS.DEFENSE_REDUCED:
        link_update_attack_defence();
        break;
      case CURSE_EFFECTS.TOUGH_ENEMIES:
        // Increase enemy energies
        with (obj_enemy) {
          var _damage = energy_max - energy;
          enemy_set_energy(energy_index);
          energy -= _damage; // After setting the new energy index, remove the same amount of damage as before
        }
        break;
    }

    instance_destroy(id);
  }
}
