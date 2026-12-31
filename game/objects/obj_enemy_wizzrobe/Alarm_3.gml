/// @description obj_enemy_wizzrobe Alarm 3 Event - Shoot

// Feather disable GM2064

var _inst;
switch (dir) {
  case DIR_LEFT:
    _inst = instance_create_layer(x - 8, y - 7, "ObjsHigher_" + get_floor_level_string(floor_level), obj_beam, { Type: Type });
    _inst.vx = -_inst.travel_speed;
    _inst.sprite_index = spr_beam_left;
    break;
  case DIR_RIGHT:
    _inst = instance_create_layer(x + 8, y - 7, "ObjsHigher_" + get_floor_level_string(floor_level), obj_beam, { Type: Type });
    _inst.vx = _inst.travel_speed;
    _inst.sprite_index = spr_beam_right;
    break;
  case DIR_UP:
    _inst = instance_create_layer(x, y - 14, "ObjsHigher_" + get_floor_level_string(floor_level), obj_beam, { Type: Type });
    _inst.vy = -_inst.travel_speed;
    _inst.sprite_index = spr_beam_up;
    hit_allowed_timer = 3;
    break;
  case DIR_DOWN:
    _inst = instance_create_layer(x, y + 6, "ObjsHigher_" + get_floor_level_string(floor_level), obj_beam, { Type: Type });
    _inst.vy = _inst.travel_speed;
    _inst.sprite_index = spr_beam_down;
    break;
}
_inst.image_index = Type;
_inst.damage = attack;

if (obj_camera.in_view(_inst.x, _inst.y) && !audio_is_playing(snd_medusa))
  audio_play_sound(snd_medusa, 1, false);

enemy_update_state(ENEMY_STATE.SLEEP);
