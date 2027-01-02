enum INTRO_STATE {
  PRE_INTRO,
  INTRO,
  FADE,
  START
}

global.rain_sound = noone;
global.rain_is_cut = false; // True while rain_update() keeps it silent
#macro RAIN_GAIN_INSIDE 0.3
