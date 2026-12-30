enum AGHANIM_SCRIPT {
  PAUSE,
  CHARGE_L,
  CHARGE_R,
  CHARGE_LR,
  SHOOT,
  MOVE,
  BOMBS,
  GRAVITY_BALL
}

enum AGHANIM_WEAPON {
  ENERGY_BALL,
  BLUE_BALLS
}

global.aghanim_hand_pos[DIR_UP] = [-9, -28, 9, -28];
global.aghanim_hand_pos[DIR_DOWN] = [11, -22, -11, -22];
global.aghanim_hand_pos[DIR_LEFT] = [-8, -17, -8, -23];
global.aghanim_hand_pos[DIR_RIGHT] = [8, -23, 8, -17];
global.aghanim_hand_pos[DIR_BOTTOM_LEFT] = [-3, -14, -11, -22];
global.aghanim_hand_pos[DIR_BOTTOM_RIGHT] = [11, -22, 3, -14];
