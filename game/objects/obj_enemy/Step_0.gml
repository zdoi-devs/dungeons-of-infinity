/// @description obj_enemy Step Event

if (check_for_water) {
  in_water = on_water_tile(floor_level == UPPER ? global.tmid_water_upper : global.tmid_water_lower, x, y_base);
}

if (global.paused)
  exit;

jump_landed = false;
if (gravity_status && gravity_amount != 0) {
  vz += gravity_amount;
  if (vz < -10)
    vz = -10;
  z += vz;

  if (z <= 0) {
    z = 0;
    vz = 0;
    gravity_status = false;
    jump_landed = true;
  }
}

if (state == ENEMY_STATE.STONE) {
  vx = 0;
  vy = 0;
  obj_set_image_speed(0);
}

old_pos_x = x;
old_pos_y = y_base;
var _collision_success = true;
var _contain_in_room_bounce = (contain_in_room_bounce && state != ENEMY_STATE.KNOCK_BACK);

if (!ignore_walls)
  _collision_success = wall_collision(collided_wall_list, vx, 0, obj_wall);
wall_collide_x = (ds_list_size(collided_wall_list) > 0);
if (wall_collide_x) {
  if (state != ENEMY_STATE.KNOCK_BACK && wall_collide_bounce) {
    vx *= -wall_collide_bounce_new_v_factor;
  } else {
    vx = 0;
  }
}

// For enemies that fly around randomly, we have to check if they go out of bounds. If so, bounce them back in
if (obj_camera.room_transition == DIR_NONE && contain_in_room) {
  if (x + vx <= global.current_room_x + 16 || x + vx >= global.current_room_x + global.current_room_w - 16) {
    vx = vx * (_contain_in_room_bounce ? -wall_collide_bounce_new_v_factor : 0);

    wall_collide_x = true;
  }
}

x += vx;

if (!ignore_walls)
  _collision_success = wall_collision(collided_wall_list, 0, vy, obj_wall);
wall_collide_y = (ds_list_size(collided_wall_list) > 0);
if (wall_collide_y) {
  if (state != ENEMY_STATE.KNOCK_BACK && wall_collide_bounce) {
    vy *= -wall_collide_bounce_new_v_factor;
  } else {
    vy = 0;
  }
}

// For enemies that fly around randomly, we have to check if they go out of bounds. If so, bounce them back in
if (obj_camera.room_transition == DIR_NONE && contain_in_room) {
  if (y_base + vy <= global.current_room_y + 16 || y_base + vy >= global.current_room_y + global.current_room_h - 16) {
    vy = vy * (_contain_in_room_bounce ? -wall_collide_bounce_new_v_factor : 0);
    wall_collide_y = true;
  }
}

obj_set_y(y_base + vy);

if (!_collision_success) {
  // It is stuck in a wall, so move it back to its last position and destroy it
  x = old_pos_x;
  obj_set_y(old_pos_y);
  var _inst = instance_create_layer(obj_center_x(), obj_center_y(), "ObjsHighest", obj_enemy_destroy);
  destroyed = true;
  instance_destroy(id);
  exit;
}

if (instance_exists(on_fire_inst)) {
  on_fire_inst.x = x;
  on_fire_inst.y = y - 2;
}

if (hit_allowed_timer > 0) {
  hit_allowed_timer--;
  if (hit_allowed_timer <= 0) {
    hit_allowed = true;
    hit_allowed_timer = 0;
  }
}

hit_started = false;
knock_back_done = false; // These turn true when these states are done to signal the children in their step function so they can change to whatever state they need to
pushback_done = false;
stun_done = false;
shock_done = false;
pre_destroyed = false;

enemy_check_hit();

enemy_step_state();
