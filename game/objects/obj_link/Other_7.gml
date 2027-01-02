/// @description obj_link Animation End Event

switch (state) {
  case LINK_STATE.SWORD:
    link_update_state(LINK_STATE.STANDING);

    if (input_check("sword") && sword_charge_allowed) { // Still pressing button, engage spin charge
      sword_charge += sword_charge_speed;
      var _floor_level_str = get_floor_level_string(floor_level);
      var _sword_inst = instance_create_layer(x, y, "Objs_" + _floor_level_str, obj_sword);
      _sword_inst.floor_level = floor_level;
    }

    link_update_sprites();

    break;

  case LINK_STATE.BOW:
    arrow_create();
    link_update_state(LINK_STATE.STANDING);
    obj_set_image_speed(1);
    break;

  case LINK_STATE.ROD:
  case LINK_STATE.BOOMERANG:
    link_update_state(LINK_STATE.STANDING);
    break;

  case LINK_STATE.POWDER:
    link_update_state(LINK_STATE.STANDING);
    with (obj_villager_treeman) {
      if (transform_init) {
        global.paused = true;
        with (obj_link) {
          link_update_state(LINK_STATE.IDLE);
        }
      }
    }
    break;

  case LINK_STATE.SWORD_POKE:
    invincible = false;
    link_update_state(LINK_STATE.STANDING);
    break;

  case LINK_STATE.SWORD_SPIN:
    invincible = false;
    link_update_state(LINK_STATE.STANDING);
    break;

  case LINK_STATE.FALLING:
    x = fall_spawn_x;
    y = fall_spawn_y;
    floor_level = fall_spawn_floor_level;
    facing = fall_spawn_facing;
    lamp_dim = floor_level;
    bounce_back = false;
    health_add(-1);
    if (LINK_HEALTH > 0) {
      link_update_state(LINK_STATE.STANDING);
      link_enable_flashing();
    }

    break;
}
