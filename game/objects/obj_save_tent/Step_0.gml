/// @description obj_save_tent Step Event

if (db_started) {
  if (!instance_exists(global.db_inst)) {
    if (global.db_exit_code == 1) {
      with (tent_fire_inst) {
        if (!fire_lit) {
          var _fire_inst = instance_create_layer(x + 8, y + 4, "ObjsHigher_" + floor_level_str, obj_fire_effect);
          _fire_inst.sprite_index = spr_fire_effect_continuous;
          _fire_inst.animation_end_destroy = false;
          _fire_inst.can_pause = false;
          audio_play_sound(snd_lamp, 1, false);
          fire_lit = true;
        }
      }

      alarm[0] = 25;
      with (obj_link) {
        x = other.x + 16;
        y = other.y + 26;
        layer = global.layer_id_objs_floor_upper;
        link_update_state(LINK_STATE.IDLE);
      }
      global.paused = true;
    }
    db_started = false;
  }
}
