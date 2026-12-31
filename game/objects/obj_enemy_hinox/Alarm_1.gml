/// @description obj_enemy_hinox Alarm 1 Event - Stand delay

var _next_state;
if (floor_level != obj_link.floor_level || distance_to_object(obj_wall) <= 8 || distance_to_object(obj_link) >= 128) {
  enemy_update_state(ENEMY_STATE.WALKING);
} else {
  if (obj_link.cape || instance_number(obj_bomb) >= 5) { // Don't shoot if there's too many bombs. Otherwise it gets too crazy in large rooms with many Hinoxes
    _next_state = choose(ENEMY_STATE.WALKING, ENEMY_STATE.RUNNING);
  } else {
    _next_state = choose(ENEMY_STATE.WALKING, ENEMY_STATE.RUNNING, ENEMY_STATE.SHOOTING, ENEMY_STATE.SHOOTING, ENEMY_STATE.SHOOTING, ENEMY_STATE.SHOOTING);
  }

  enemy_update_state(_next_state);
}
