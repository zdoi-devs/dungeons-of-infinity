/// @description obj_zerberk_hero Step Event

// Feather disable GM2064

if (global.arcade_active_inst.state != ARCADE_STATE.GAME_STARTED && global.arcade_active_inst.state != ARCADE_STATE.SPECIAL)
  exit;

vx = 0;
vy = 0;

if (shooting || dead)
  exit;

if (mini_arcade) {
  if (obj_zerberk_mini_arcade_game.state == MINI_ARCADE_STATE.START) {
    if (input_check_pressed("menu_access")) {
      input_clear_momentary(true);
      instance_destroy(mini_aracde_inst);
      mini_arcade = false;
      global.arcade_active_inst.state = ARCADE_STATE.GAME_STARTED;
    }
    exit;
  }
}

var _key_up = input_check("up");
var _key_down = input_check("down");
var _key_left = input_check("left");
var _key_right = input_check("right");

if (_key_left) {
  vx = -travel_speed;
  dir = -1;
}
if (_key_right) {
  vx = travel_speed;
  dir = 1;
}
if (_key_up) {
  vy = -travel_speed;
}
if (_key_down) {
  vy = travel_speed;
}

if (input_check_pressed("sword")) {
  sprite_index = spr_zerberk_hero_shooting;

  audio_play_sound(snd_zerberk_hero_laser, 0.5, false);

  shooting = true;
  alarm[0] = 16;

  if (_key_right && _key_down) {
    image_index = 3;
    instance_create_layer(x + 2, y - 11, layer, obj_zerberk_laser, { image_index: 1, vx: laser_v, vy: laser_v, from: 0 });
    exit;
  }
  if (_key_right && _key_up) {
    image_index = 1;
    instance_create_layer(x + 2, y - 13, layer, obj_zerberk_laser, { image_index: 3, vx: laser_v, vy: -laser_v, from: 0 });
    exit;
  }
  if (_key_left && _key_down) {
    image_index = 3;
    instance_create_layer(x - 3, y - 11, layer, obj_zerberk_laser, { image_index: 3, vx: -laser_v, vy: laser_v, from: 0 });
    exit;
  }
  if (_key_left && _key_up) {
    image_index = 1;
    instance_create_layer(x - 3, y - 13, layer, obj_zerberk_laser, { image_index: 1, vx: -laser_v, vy: -laser_v, from: 0 });
    exit;
  }

  if (_key_right) {
    image_index = 2;
    instance_create_layer(x + 4, y - 12, layer, obj_zerberk_laser, { image_index: 0, vx: laser_v, vy: 0, from: 0 });
    exit;
  }
  if (_key_left) {
    image_index = 2;
    instance_create_layer(x - 5, y - 12, layer, obj_zerberk_laser, { image_index: 0, vx: -laser_v, vy: 0, from: 0 });
    exit;
  }
  if (_key_up) {
    image_index = 0;
    instance_create_layer(x + (dir == 1 ? 2 : -3), y - 16, layer, obj_zerberk_laser, { image_index: 2, vx: 0, vy: -laser_v, from: 0 });
    exit;
  }
  if (_key_down) {
    image_index = 4;
    instance_create_layer(x + (dir == 1 ? 2 : -3), y - 7, layer, obj_zerberk_laser, { image_index: 2, vx: 0, vy: laser_v, from: 0 });
    exit;
  }

  if (dir == 1) {
    image_index = 2;
    instance_create_layer(x + 4, y - 12, layer, obj_zerberk_laser, { image_index: 0, vx: laser_v, vy: 0, from: 0 });
    exit;
  } else {
    image_index = 2;
    instance_create_layer(x - 5, y - 12, layer, obj_zerberk_laser, { image_index: 0, vx: -laser_v, vy: 0, from: 0 });
    exit;
  }
}

if (vx == 0 && vy == 0) {
  sprite_index = spr_zerberk_hero_standing;
} else {
  if (vx != 0 && vy != 0) {
    vx *= 0.8;
    vy *= 0.8;
  }
  sprite_index = spr_zerberk_hero_running;
  x += vx;
  y += vy;
}

if (zerberk_wall_collision_x(id) || zerberk_wall_collision_y(id) || place_meeting(x, y, obj_zerberk_robot)) {
  zerberk_hero_death();
  exit;
}

var _mini_arcade_collide = place_meeting(x, y, obj_zerberk_mini_arcade);
if (mini_arcade_check && _mini_arcade_collide) {
  mini_aracde_inst = instance_create_layer(0, 0, layer, obj_zerberk_mini_arcade_game);
  mini_aracde_inst.depth = depth - 10;
  mini_arcade = true;
  mini_arcade_check = false;
  sprite_index = spr_zerberk_hero_standing;
  global.arcade_active_inst.state = ARCADE_STATE.SPECIAL;
}

if (!mini_arcade_check && !_mini_arcade_collide) {
  if (mini_aracde_inst != noone) {
    instance_destroy(mini_aracde_inst);
    global.arcade_active_inst.state = ARCADE_STATE.GAME_STARTED;
  }

  mini_arcade = false;
  mini_arcade_check = true;
}
