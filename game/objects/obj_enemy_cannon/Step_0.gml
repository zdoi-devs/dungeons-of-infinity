/// @description obj_enemy_cannon Step Event

event_inherited();

if (hit_started) {
  instance_destroy(wall_inst);
  exit;
}

// in spawn_enemies(), it checks for walls to place enemies, so the wall can't be created in the create event since it will detect that wall and never find a good spot
// Any enemies that need walls should do it this way
if (wall_init) {
  wall_inst = wall_obj_create("Objs_" + floor_level_str, x - 8, y - 8, 2, 2);
  wall_inst.block_projectiles = false;
  wall_inst.block_items = false;
  wall_inst.is_enemy = true;
  wall_init = false;
}

if (shoot_ready && obj_link.state == LINK_STATE.SWORD && !stop_watch && state != ENEMY_STATE.STONE && state != ENEMY_STATE.FROZEN) {
  var _dir = dir_face_link();

  var _shot_x = x;
  var _shot_y = y;

  switch (_dir) {
    case DIR_UP:
      _shot_y -= 8;
      break;
    case DIR_DOWN:
      _shot_y += 8;
      break;
    case DIR_LEFT:
      _shot_x -= 8;
      break;
    case DIR_RIGHT:
      _shot_x += 8;
      break;
  }

  var _inst = instance_create_layer(_shot_x, _shot_y, "ObjsHigher_" + floor_level_str, obj_red_ball);
  var _angle = dir_angle(_dir);
  _inst.vx = lengthdir_x(2, _angle);
  _inst.vy = lengthdir_y(2, _angle);
  if (obj_camera.in_view(_shot_x, _shot_y))
    audio_play_sound_stopall(snd_medusa);

  shoot_ready = false;
}

if (!shoot_ready && obj_link.state != LINK_STATE.SWORD)
  shoot_ready = true;
