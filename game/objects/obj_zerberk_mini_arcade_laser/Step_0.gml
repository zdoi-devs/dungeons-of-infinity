/// @description obj_zerberk_mini_arcade_laser Step Event

y += vy;

var _alien_inst = instance_place(x, y, obj_zerberk_mini_arcade_alien);
if (_alien_inst != noone) {
  obj_zerberk_mini_arcade_game.score_points++;
  instance_create_depth(_alien_inst.x, _alien_inst.y, depth - 5, obj_zerberk_mini_arcade_explosion);
  instance_destroy(_alien_inst);
  instance_destroy(id);
  sound_play(choose(SND_ZERBERK_MINI_ARCADE_HIT1, SND_ZERBERK_MINI_ARCADE_HIT2, SND_ZERBERK_MINI_ARCADE_HIT3));
}

if (y < 0)
  instance_destroy(id);
