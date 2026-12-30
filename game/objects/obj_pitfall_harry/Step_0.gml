/// @description obj_pitfall_harry Step Event

if (killed || global.arcade_active_inst.state != ARCADE_STATE.GAME_STARTED)
  exit;

action_move_left = false;
action_move_right = false;

if (!action_jumping) {
  if (input_check("left"))
    action_move_left = true;
  if (input_check("right"))
    action_move_right = true;
  if (input_check_pressed("sword")) {
    action_jumping = true;
    vy = -1.5;
    audio_play_sound(snd_pitfall_sound_jump, 1, false);
  }
}

if (action_move_right) {
  dir = 1;
  vx = 1;
  sprite_index = spr_pitfall_harry_running;
} else if (action_move_left) {
  dir = -1;
  vx = -1;
  sprite_index = spr_pitfall_harry_running;
} else if (action_jumping) {
  vy += 0.1;
  sprite_index = spr_pitfall_harry_jumping;
} else {
  sprite_index = spr_pitfall_harry_standing;
  vx = 0;
}

x += vx;
y += vy;

if (x < global.arcade_active_inst.cam_x_min + 8)
  x = global.arcade_active_inst.cam_x_min + 8;
if (vy != 0 && y >= global.arcade_active_inst.harry_start_y) {
  y = global.arcade_active_inst.harry_start_y;
  action_jumping = false;
  vy = 0;
}

var _treasure_inst = instance_place(x, y, obj_pitfall_treasure);
if (_treasure_inst != noone) {
  audio_play_sound(snd_pitfall_sound_treasure, 1, false);
  if (audio_is_playing(snd_pitfall_music2)) {
    audio_stop_sound(global.arcade_active_inst.music);
    global.arcade_active_inst.music = audio_play_sound(snd_pitfall_music1, 0.5, false);
  }

  global.arcade_active_inst.score_points += _treasure_inst.points;

  instance_destroy(_treasure_inst);
}

var _enemy_inst = instance_place(x, y, obj_pitfall_enemy);
if (_enemy_inst != noone) {
  audio_stop_sound(global.arcade_active_inst.music);
  audio_play_sound(snd_pitfall_sound_killed, 1, false);
  sprite_index = spr_pitfall_harry_standing;
  killed_flash_counter = 12;
  alarm[0] = 10;
  killed = true;
}
