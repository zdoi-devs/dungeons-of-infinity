/// @description obj_zerberk_mini_arcade_game Alarm 4 Event - Explosion Timer

if (explode_count < 25) {
  explode_count++;
  instance_create_depth(obj_zerberk_mini_arcade_ship.x + irandom_range(-12, 12), obj_zerberk_mini_arcade_ship.y + irandom_range(-12, 0), obj_zerberk_mini_arcade_ship.depth - 5, obj_zerberk_mini_arcade_explosion);
  alarm[4] = 4;
} else {
  with (obj_zerberk_mini_arcade_alien)
    instance_destroy(id);
  with (obj_zerberk_mini_arcade_ship)
    instance_destroy(id);
  with (obj_zerberk_mini_arcade_laser)
    instance_destroy(id);
  with (obj_zerberk_mini_arcade_explosion)
    instance_destroy(id);
  explode_count = 0;
  arcade_hiscore_check(ARCADE_GAME.SPORK_INVADERS);
  state = MINI_ARCADE_STATE.GAME_OVER;
}
