/// @function npc_update_state(_new_state)
/// @desc Switches the NPC to a new state.
/// @self Id.Instance
/// @param {Enum.NPC_STATE} _new_state State to switch to
function npc_update_state(_new_state) {
  state = _new_state;

  switch (state) {
    case NPC_STATE.IDLE:
      image_index = 0;
      obj_set_image_speed(0);
      vx = 0;
      vy = 0;
      alarm[0] = -1;
      break;

    case NPC_STATE.WALKING:
      obj_set_image_speed(1);
      image_index = image_index ^^ 1;
      vx = sign(path_x[path[path_index_to]] - path_x[path[path_index_from]]) * path_move_speed;
      vy = sign(path_y[path[path_index_to]] - path_y[path[path_index_from]]) * path_move_speed;
      npc_update_dir();
  }
}

/// @function npc_set_next_path_index()
/// @desc Makes the NPC head for the next point of its path.
/// @self Id.Instance
function npc_set_next_path_index() {
  path_index_from = path_index_to;
  path_index_to = (path_index_to + 1) mod path_nodes;
}

/// @function npc_update_dir()
/// @desc Turns the NPC towards the direction it is moving in.
/// @self Id.Instance
function npc_update_dir() {
  if (vx > 0)
    dir = DIR_RIGHT;
  else if (vx < 0)
    dir = DIR_LEFT;
  else if (vy > 0)
    dir = DIR_DOWN;
  else if (vy < 0)
    dir = DIR_UP;

  switch (dir) {
    case DIR_UP:
      if (spr_up > -1)
        sprite_index = spr_up;
      break;
    case DIR_DOWN:
      if (spr_down > -1)
        sprite_index = spr_down;
      break;
    case DIR_LEFT:
      if (spr_left > -1)
        sprite_index = spr_left;
      break;
    case DIR_RIGHT:
      if (spr_right > -1)
        sprite_index = spr_right;
      break;
  }
}

/// @function npc_set_response(_response_index)
/// @desc Starts the dialogue for the answer the player picked.
/// @self Id.Instance
/// @param {Real} _response_index Index of the answer
function npc_set_response(_response_index) {
  response_index = _response_index;
  db_init = true;
  db_delay = true;
  alarm[0] = db_delay_len;
  global.paused = true;
  with (obj_link) {
    link_update_state(LINK_STATE.IDLE);
  }
}
