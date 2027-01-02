/// @description obj_zerberk_mini_arcade_ship Step Event

if (game_over)
  exit;

var _key_left = input_check("left");
var _key_right = input_check("right");
var _key_shoot = input_check("sword");

vx = 0;

if (_key_left)
  vx = -2;
if (_key_right)
  vx = 2;

x += vx;

x = clamp(x, 5, obj_zerberk_mini_arcade_game.game_w - 5);

if (_key_shoot) {
  if (gun_active && !shoot) {
    instance_create_depth(x, y - 8, depth + 5, obj_zerberk_mini_arcade_laser);
    alarm[0] = 12;
    shoot = true;
  }
} else {
  gun_active = true;
  shoot = false;
  alarm[0] = -1;
}
