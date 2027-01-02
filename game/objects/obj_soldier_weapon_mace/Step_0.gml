/// @description obj_soldier_weapon_mace Step Event

if (global.paused)
  exit;

if (soldier_inst.state == ENEMY_STATE.ON_FIRE || soldier_inst.state == ENEMY_STATE.FROZEN || soldier_inst.state == ENEMY_STATE.STONE || soldier_inst.stop_watch) {
  can_hurt_link_when_soldier_hurt = false;
  exit;
}

if (spin_contract) {
  spin_dist -= spin_extend_speed;
  if (spin_dist <= 0) {
    spin_dist = 0;
    spin_contract = false;
    with (soldier_inst) {
      alarm[3] = idle_delay;
    }
  }
}

if (spin_extend) {
  spin_dist += spin_extend_speed;
  if (spin_dist >= spin_dist_end) {
    spin_dist = spin_dist_end;
    spin_extend = false;
    spin_contract = true;
  }
}

spin = spin_dist != 0;
spin_angle = (spin_angle + spin_speed) mod 360;

// Like in A Link to the Past, it is silent once the chain is halfway back in
if (spin && !(spin_contract && spin_dist <= spin_dist_end / 2)) {
  if (spin_sound_delay <= 0) {
    sound_play(SND_FLAIL);
    spin_sound_delay = spin_sound_delay_len;
  }
  spin_sound_delay--;
} else {
  spin_sound_delay = 0;
}

layer = (spin ? global.layer_id_objs_highest : idle_layer);
