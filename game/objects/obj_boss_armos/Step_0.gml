/// @description obj_boss_armos Step Event

event_inherited();

if (knock_back_done) { // This only occurs if there's still energy left after knockback

  enemy_update_state(obj_boss_armos_c.state);

  switch (obj_boss_armos_c.state) {
    case ENEMY_STATE.JUMPING:
      if (!obj_boss_armos_c.alttp_logic)
        armos_waypoints_calculate(id);
      break;

    case ENEMY_STATE.SHOOTING:
      vx = 0;
      vy = 0;
      if (!obj_boss_armos_c.alttp_logic) {
        hit_allowed = false;
        can_hurt_link = false;
      }
      break;
  }
}
if (pre_destroyed) { // This only occurs if enemy will be destroyed, knock_back_done above is not called

  obj_boss_armos_c.armos_status[section_index] = false;
  obj_boss_armos_c.armos_left--;
  obj_boss_armos_c.last_armos_x = x;
  obj_boss_armos_c.last_armos_y = y_base;

  if (obj_boss_armos_c.armos_left == 1 && !obj_boss_armos_c.alttp_logic) {
    with (obj_boss_armos) {
      if (obj_boss_armos_c.armos_status[section_index]) {
        enemy_set_energy(global.enemy_data[object_index].energy_index);
        obj_boss_armos_c.last_armos_inst = id;
        image_index = 1;
        break;
      }
    }
  }

  if (obj_boss_armos_c.armos_left <= 0) {
    with (obj_cape) {
      instance_destroy(id);
    }
  }

  if (obj_boss_armos_c.alttp_visuals)
    visible = false; // The explosion draws it

  pre_destroyed = false;
}

PAUSE_CHECK;
