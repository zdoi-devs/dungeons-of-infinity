/// @description obj_boss_moldorm_tail End Step Event

large_body_collision = place_meeting(x, y, obj_boss_moldorm) || place_meeting(x, y, obj_boss_moldorm_body_l);

if (obj_link.state != LINK_STATE.FALLING_OVER_EDGE && obj_link.state != LINK_STATE.FALLING && obj_boss_moldorm.state == ENEMY_STATE.WALKING) {
  if (hit_started && !large_body_collision) {
    var _hit = false;

    switch (hit_link_weapon_class) {
      case LINK_WEAPON_CLASS.SWORD:
        obj_boss_moldorm.energy -= global.link_sword_damage[link_get_attack()][obj_boss_moldorm.energy_index];
        _hit = true;
        break;

      case LINK_WEAPON_CLASS.ARROW:
        obj_boss_moldorm.energy -= 1.5;
        _hit = true;
        break;

      case LINK_WEAPON_CLASS.FIRE:
      case LINK_WEAPON_CLASS.ICE:
      case LINK_WEAPON_CLASS.TRANSFORM:
      case LINK_WEAPON_CLASS.STONE:
        obj_boss_moldorm.energy -= 2;
        _hit = true;
        break;
    }

    if (_hit) {
      if (obj_boss_moldorm.energy <= ENEMY_ENERGY_CONSIDERED_DEAD) {
        obj_boss_moldorm.energy = 0;
        obj_boss_moldorm.state = ENEMY_STATE.KILLED;
        audio_play_sound(snd_boss_destroy, 1, false);
        audio_stop_sound(snd_moldorm_skitter);
        with (obj_cape) {
          instance_destroy(id);
        }
        instance_destroy();
        obj_boss_moldorm.alarm[5] = 120;
      } else {
        obj_boss_moldorm.state = ENEMY_STATE.HIT;
        audio_play_sound(snd_boss_hit, 1, false);
        obj_boss_moldorm.alarm[2] = 30;
      }
    }
  }
}
