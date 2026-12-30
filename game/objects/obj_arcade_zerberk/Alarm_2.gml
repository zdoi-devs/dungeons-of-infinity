/// @description obj_arcade_zerberk Alarm 2 Event - Reset after death

if (lives_left == 0) {
  state = ARCADE_STATE.GAME_OVER;
  arcade_hiscore_check(ARCADE_GAME.ZERBERK);
} else {
  lives_left--;
  zerberk_level_reset();
}
