/// @description obj_zerberk_mini_arcade_game Alarm 0 Event - Create alien

if (!generate_aliens)
  exit;

instance_create_depth(irandom_range(8, game_w - 8), -8, depth, choose(obj_zerberk_mini_arcade_alien1, obj_zerberk_mini_arcade_alien2, obj_zerberk_mini_arcade_alien3, obj_zerberk_mini_arcade_alien4));
var _difficulty = 25 - (Level * 5);
if (_difficulty < 5)
  _difficulty = 5;
alarm[0] = irandom_range(_difficulty, _difficulty + 25 - clamp(floor(Level / 2), 0, 5));
