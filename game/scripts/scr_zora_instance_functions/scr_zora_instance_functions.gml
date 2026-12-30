// Feather disable GM2064

/// @function zora_splash()
/// @desc Creates a ring of splashes around Zora.
/// @self Id.Instance
function zora_splash() {
  var _splashes = 8;
  var _splash_angle_diff = 360 / _splashes;

  for (i = 0; i < _splashes; i++) {
    var _angle = i * _splash_angle_diff;
    var _x = x + lengthdir_x(16, _angle);
    var _y = y + lengthdir_y(16, _angle);
    instance_create_layer(_x, _y, "Objs_" + floor_level_str, obj_zora_splash, { angle: _angle });
  }

  instance_create_layer(x, y, "Objs_" + floor_level_str, obj_zora_splash_large);

  audio_play_sound(snd_water_zora, 1, false);
}
