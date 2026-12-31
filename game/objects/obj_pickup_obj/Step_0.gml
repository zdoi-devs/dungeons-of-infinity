/// @description obj_pickup_obj Step Event

if (global.paused)
  exit;

draw_shadow = false;

switch (state) {
  case PICKUP_OBJ_STATE.IDLE:
    draw_shadow = shadow_at_rest;
    break;

  case PICKUP_OBJ_STATE.PICK_UP:
    pickup_obj_reveal_contents();

    floor_level = obj_link.floor_level;
    floor_level_str = get_floor_level_string(floor_level);

    layer = layer_get_id("ObjsHigher_" + floor_level_str);

    audio_play_sound(snd_pickup, 1, false);

    state = PICKUP_OBJ_STATE.PICKED_UP;

    break;

  case PICKUP_OBJ_STATE.THROW:
    pickup_obj_init_throw();

    x = obj_link.x;
    obj_set_y(obj_link.y - 1);

    switch (obj_link.facing) {
      case DIR_UP:
        vy = -travel_speed;
        break;
      case DIR_DOWN:
        vy = travel_speed;
        break;
      case DIR_LEFT:
        vx = -travel_speed;
        break;
      case DIR_RIGHT:
        vx = travel_speed;
        break;
    }

    floor_level = obj_link.floor_level;
    floor_level_str = get_floor_level_string(floor_level);
    layer = layer_get_id("ObjsHigher_" + floor_level_str);

    if (object_index == obj_bomb) {
      if (!red)
        alarm[0] = BOMB_IGNITE_DELAY_QUICK;
    }

    audio_play_sound(snd_throw, 1, false);

    break;

  case PICKUP_OBJ_STATE.TRAVELLING:
    if (pickup_obj_step_travelling())
      exit;

    break;

  case PICKUP_OBJ_STATE.STOPPED:
    draw_shadow = shadow_at_rest;
    break;
}

pickup_obj_check_room_index();

switch (state) {
  default:
    item_check_water();
    break;

  case PICKUP_OBJ_STATE.PICK_UP:
  case PICKUP_OBJ_STATE.PICKED_UP:
  case PICKUP_OBJ_STATE.THROW:
    exit;
}
