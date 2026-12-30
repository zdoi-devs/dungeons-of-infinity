enum GRID_DIR {
  N,
  S,
  E,
  W
}

enum MINI_ARCADE_STATE {
  TITLE,
  START,
  GAME_OVER
}

global.grid_dir_x = [0, 0, 1, -1];
global.grid_dir_y = [-1, 1, 0, 0];
global.grid_dir_opposite = [GRID_DIR.S, GRID_DIR.N, GRID_DIR.W, GRID_DIR.E];

global.zerberk_robot_phrase_array = [snd_zerberk_robot_phrase_alert,
  snd_zerberk_robot_phrase_charge,
  snd_zerberk_robot_phrase_fight_human,
  snd_zerberk_robot_phrase_human_detected,
  snd_zerberk_robot_phrase_human_escape,
  snd_zerberk_robot_phrase_intruder_detected,
  snd_zerberk_robot_phrase_intruder_escape,
  snd_zerberk_robot_phrase_kill_human,
  snd_zerberk_robot_phrase_kill_intruder,
  snd_zerberk_robot_phrase_shoot_intruder];

#macro ZERBERK_ROBOT_PHRASES 10

global.zerberk_robot_phrase_indexes = [];
