/// @description obj_crystal_end Step Event

if (!setup) {
  if (obj_link.y <= 1156) {
    obj_link.facing = DIR_UP;
    var _x = obj_camera.X + obj_camera.w_2;
    cx[0] = _x - 4;
    cy[0] = obj_link.y - 16;
    cz[0] = 8;
    cx[1] = _x + 4;
    cy[1] = obj_link.y - 16;
    cz[1] = 8;
    cx[2] = _x;
    cy[2] = obj_link.y - 16;
    cz[2] = 8;
    with (obj_link)
      link_update_state(LINK_STATE.IDLE);
    alarm[4] = 60;

    music_fade(0, 60);
    setup = true;
  }
  exit;
}

if (spawn) {
  for (var i = 0; i < 3; i++) {
    cx[i] += lengthdir_x(c_speed[i], c_angle[i]);
    cy[i] += lengthdir_y(c_speed[i], c_angle[i]);
    cz[i] += 0.075;
  }
}

if (attack) {
  attack_v += attack_a;

  c_vx[0] = lengthdir_x(attack_v, c_dir[0]);
  c_vy[0] = lengthdir_y(attack_v, c_dir[0]);
  c_vx[1] = lengthdir_x(attack_v, c_dir[1]);
  c_vy[1] = lengthdir_y(attack_v, c_dir[1]);
  c_vx[2] = lengthdir_x(attack_v, c_dir[2]);
  c_vy[2] = lengthdir_y(attack_v, c_dir[2]);

  cx[attack_turn] += c_vx[attack_turn];
  cy[attack_turn] += c_vy[attack_turn];
  cz[attack_turn] -= (0.48 * attack_v);

  if (cy[attack_turn] <= gate_y + 12) {
    audio_play_sound(snd_crash, 1, false);
    obj_camera.alarm[0] = 30;
    obj_camera.shake_amount = 2;
    attack_screen_fade_dir = 1;
    c_visible[attack_turn] = false;
    attack_v = 0;
    attack_turn++;
    attack = false;
    if (attack_turn < 3)
      alarm[5] = 60;
  }
}

attack_screen_fade += (attack_screen_fade_dir * attack_screen_fade_v);
if (attack_screen_fade >= 1) {
  attack_screen_fade_dir = -1;
  if (attack_turn == 3) {
    curse_done(); // Remove any curse during the last whiteout
  }
}
if (attack_screen_fade <= 0) {
  attack_screen_fade = 0;
  attack_screen_fade_dir = 0;
  if (attack_turn == 3) {
    if (instance_exists(obj_final_boss_gate)) {
      obj_final_boss_gate.destroyed = true;
    }
    with (obj_link)
      link_update_state(LINK_STATE.STANDING);
    instance_destroy(id);
  }
}
