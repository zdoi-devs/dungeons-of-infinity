// Feather disable GM2064

/// @function cannon_step_alttp()
/// @desc Shoots again and again while Link has his sword out on the same floor, like in A Link to the Past.
/// @self Id.Instance
function cannon_step_alttp() {
  if (stop_watch || state == ENEMY_STATE.STONE || state == ENEMY_STATE.FROZEN)
    exit;

  if (shoot_timer > 0)
    shoot_timer--;

  if (shoot_timer == 0) {
    if (cannon_sees_sword())
      shoot_timer = CANNON_SHOOT_FRAMES;
  } else if (shoot_timer == CANNON_SHOOT_FRAMES - CANNON_ALTTP_DELAY) {
    cannon_shoot_alttp(dir_angle(cannon_get_link_dir()));
  }
}

/// @function cannon_link_runs()
/// @desc Checks whether Link dashes and is done charging up.
/// @return {Bool} True if he does
function cannon_link_runs() {
  return obj_link.state == LINK_STATE.DASH && obj_link.dash_charge < 0;
}

/// @function cannon_sees_sword()
/// @desc Checks whether Link swings or holds out his sword on the floor of the cannon. Dashing counts too, even
/// without a sword.
/// @self Id.Instance
/// @return {Bool} True if he does
function cannon_sees_sword() {
  if (!collision_check_floor_level(floor_level, obj_link.id))
    return false;

  switch (obj_link.state) {
    case LINK_STATE.SWORD:
    case LINK_STATE.SWORD_SPIN:
    case LINK_STATE.SWORD_POKE:
      return true;
  }

  return obj_link.sword_charge > 0 || cannon_link_runs();
}

/// @function cannon_get_link_dir()
/// @desc Returns which of the four directions the cannon shoots in to hit Link. The original measures from a point
/// a bit off the middle, so the borders between the directions are not exactly diagonal.
/// @self Id.Instance
/// @return {Real} Direction macro
function cannon_get_link_dir() {
  var _distance_x = floor(obj_link.x) - floor(x) - 4;
  var _distance_y = floor(obj_link.y) - floor(y) - 9;

  if (abs(_distance_x) >= abs(_distance_y))
    return _distance_x < 0 ? DIR_LEFT : DIR_RIGHT;

  return _distance_y < 0 ? DIR_UP : DIR_DOWN;
}

/// @function cannon_shoot_alttp(_angle)
/// @desc Shoots a red energy ball.
/// @self Id.Instance
/// @param {Real} _angle Angle in degrees
function cannon_shoot_alttp(_angle) {
  var _shot_x = x + lengthdir_x(CANNON_ALTTP_DISTANCE, _angle);
  var _shot_y = y + lengthdir_y(CANNON_ALTTP_DISTANCE, _angle);

  var _inst = instance_create_layer(_shot_x, _shot_y, "ObjsHigher_" + floor_level_str, obj_red_ball);
  _inst.vx = lengthdir_x(CANNON_ALTTP_SPEED, _angle);
  _inst.vy = lengthdir_y(CANNON_ALTTP_SPEED, _angle);

  if (obj_camera.in_view(_shot_x, _shot_y))
    sound_restart(SND_MEDUSA);
}
