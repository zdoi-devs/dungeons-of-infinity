/// @description obj_enemy_goriya Step Event

event_inherited();

if (knock_back_done || stun_done) {
  var _face_link_dir = dir_face_link();

  switch (Type) {
    case 0:
      enemy_update_state(ENEMY_STATE.WALKING);
      if (!alttp_logic)
        goriya_update_dir(opposite_dir(_face_link_dir));
      break;

    case 1:
      enemy_update_state(alttp_logic ? ENEMY_STATE.WALKING : ENEMY_STATE.STANDING);
      dir = _face_link_dir;
      enemy_update_sprite(state);
      open_mouth = true;
      alarm[0] = -1;
      alarm[1] = 10;
      alarm[3] = -1;
      break;
  }
}

PAUSE_CHECK;

var _link_active = (!obj_link.cape && obj_link.state != LINK_STATE.FALLING);

if (alttp_logic) {
  goriya_step_alttp();
} else if (state == ENEMY_STATE.WALKING) {
  link_pull_vx = 0;
  link_pull_vy = 0;

  enemy_update_v(travel_speed);

  if (_link_active) {
    switch (Type) {
      case 0: // green
        var _dir_from_link = point_direction(obj_link.x, obj_link.y, x, y);
        link_pull_vx = lengthdir_x(0.25, _dir_from_link);
        link_pull_vy = lengthdir_y(0.25, _dir_from_link);
        break;

      case 1: // red
        var _dir_to_link = point_direction(x, y, obj_link.x, obj_link.y);
        link_pull_vx = lengthdir_x(0.25, _dir_to_link);
        link_pull_vy = lengthdir_y(0.25, _dir_to_link);

        break;
    }

    vx += link_pull_vx;
    vy += link_pull_vy;
  }

  if (wall_collide_x && (dir == DIR_LEFT || dir == DIR_RIGHT))
    goriya_update_dir(choose(opposite_dir(dir), enemy_wall_collision_new_dir(HORIZONTAL)));
  if (wall_collide_y && (dir == DIR_UP || dir == DIR_DOWN))
    goriya_update_dir(choose(opposite_dir(dir), enemy_wall_collision_new_dir(VERTICAL)));
}

if (Type == 1 && _link_active) {
  var _link_in_sight = enemy_link_in_sight(dir, sight_offset, sight_dist);

  if (!open_mouth && can_shoot && _link_in_sight) {
    if (!alttp_logic)
      enemy_update_state(ENEMY_STATE.STANDING);
    open_mouth = true;
    alarm[0] = 30;
    alarm[1] = 20;
    alarm[3] = -1;
  }
}
