/// @description obj_boss_aghanim Step Event

// Feather disable GM2064
event_inherited();

lighting_update_light_radius(room_index, light_index, light_radius[irandom(4)]);

if (intro) {
  PAUSE_CHECK; // It can exit, so it has to be in the event itself
  aghanim_step_intro();
  exit;
}

if (hit_started) {
  image_index = 0;
}

if (knock_back_done) {
  enemy_update_state(ENEMY_STATE.IDLE);
  alarm[0] = -1;
  alarm[2] = -1;

  script_index = script_index_bomb_move;

  script_next = true;
}

if (energy <= 4) {
  knock_back_enabled = false;
  hit_sound = SND_BOSS_DESTROY;
}

if (state != ENEMY_STATE.KILLED && energy <= 0) {
  global.time_playing_total_end = time_playing_total();
  array_push(global.current_splits, global.time_playing_total_end);
  global.game_beaten = true;

  enemy_update_state(ENEMY_STATE.KILLED);
  with (obj_link) {
    link_update_state(LINK_STATE.IDLE);
    sound_stop(low_health_sound);
  }

  image_index = 0;

  alarm[0] = -1;
  alarm[2] = -1;
  alarm[4] = 30;

  with (obj_bomb) {
    instance_create_layer(x, y, effect_layer(UPPER), obj_enemy_destroy);
    instance_destroy(id);
  }

  global.stats_to_add[STAT.GAMES_WON]++;
  global.stats_to_add[STAT.MONSTERS]++;
}

if (state != ENEMY_STATE.KILLED)
  PAUSE_CHECK;

aghanim_step_script();

aghanim_step_state();
