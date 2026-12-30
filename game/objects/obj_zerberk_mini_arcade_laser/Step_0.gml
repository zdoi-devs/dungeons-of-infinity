/// @description obj_zerberk_mini_arcade_laser Step Event

y += vy;

var _alien_inst = instance_place(x, y, obj_zerberk_mini_arcade_alien);
if (_alien_inst != noone) {
  obj_zerberk_mini_arcade_game.score_points++;
  instance_create_depth(_alien_inst.x, _alien_inst.y, depth - 5, obj_zerberk_mini_arcade_explosion);
  instance_destroy(_alien_inst);
  instance_destroy(id);
  audio_play_sound(choose(snd_zerberk_mini_arcade_hit1, snd_zerberk_mini_arcade_hit2, snd_zerberk_mini_arcade_hit3), 1, false);
}

if (y < 0)
  instance_destroy(id);
