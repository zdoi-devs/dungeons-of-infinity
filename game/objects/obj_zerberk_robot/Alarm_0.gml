/// @description obj_zerberk_robot Alarm 0 Event - Shoot

// Feather disable GM2064

if (obj_zerberk_hero.dead)
  exit;

audio_play_sound(snd_zerberk_robot_laser, 0.5, false);

shooting = true;

var _alarm_min = 60 - min(2 + (ceil(obj_arcade_zerberk.Level / 3) * 2), 30);
var _alarm_max = 150 - min(5 + (ceil(obj_arcade_zerberk.Level / 3) * 5), 100);
alarm[0] = irandom_range(_alarm_min, _alarm_max);

var _dir = (round(hero_dir / 45) * 45) mod 360;

switch (_dir) {
  case 0:
    instance_create_layer(x + 4, y - 10, layer, obj_zerberk_laser, { image_index: 4, vx: laser_v, vy: 0, from: 1 });
    break;

  case 45:
    instance_create_layer(x + 3, y - 11, layer, obj_zerberk_laser, { image_index: 7, vx: laser_v * .75, vy: -laser_v * .75, from: 1 });
    break;

  case 90:
    instance_create_layer(x, y - 13, layer, obj_zerberk_laser, { image_index: 6, vx: 0, vy: -laser_v, from: 1 });
    break;

  case 135:
    instance_create_layer(x - 3, y - 11, layer, obj_zerberk_laser, { image_index: 5, vx: -laser_v * .75, vy: -laser_v * .75, from: 1 });
    break;

  case 180:
    instance_create_layer(x - 4, y - 10, layer, obj_zerberk_laser, { image_index: 4, vx: -laser_v, vy: 0, from: 1 });
    break;

  case 225:
    instance_create_layer(x - 3, y - 8, layer, obj_zerberk_laser, { image_index: 7, vx: -laser_v * .75, vy: laser_v * .75, from: 1 });
    break;

  case 270:
    instance_create_layer(x, y - 4, layer, obj_zerberk_laser, { image_index: 6, vx: 0, vy: laser_v, from: 1 });
    break;

  case 315:
    instance_create_layer(x + 2, y - 8, layer, obj_zerberk_laser, { image_index: 5, vx: laser_v * .75, vy: laser_v * .75, from: 1 });
    break;
}
