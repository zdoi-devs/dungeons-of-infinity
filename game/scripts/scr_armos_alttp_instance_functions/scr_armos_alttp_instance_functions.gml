// Feather disable GM2064

/// @function armos_step_alttp()
/// @desc Runs the fight against the Armos Knights like in A Link to the Past. Call it with obj_boss_armos_c.
/// @self Id.Instance
function armos_step_alttp() {
  if (armos_left <= 0) {
    state = ENEMY_STATE.KILLED;
    exit;
  }

  armos_step_height();

  if (last_armos_inst != noone) {
    armos_step_red();
    exit;
  }

  armos_step_formation();
  for (var i = 0; i < armos_count; i++) {
    if (instance_exists(armos_inst[i]) && armos_status[i]) {
      with (armos_inst[i])
        armos_follow_formation();
    }
  }

  // The last one turns red when the one before it is gone
  if (armos_left == 1) {
    red_delay--;
    if (red_delay <= 0)
      armos_start_red();
  }
}

/// @function armos_step_height()
/// @desc Makes all knights jump at once. The red one only falls here, as it jumps on its own.
/// @self Id.Instance
function armos_step_height() {
  z += vz;
  vz -= ARMOS_ALTTP_GRAVITY;

  if (z < 0) {
    z = 0;
    vz = 0;
    if (last_armos_inst == noone) {
      vz = ARMOS_ALTTP_JUMP_SPEED;
      armos_play_stomp();
    } else if (red_slams) {
      red_slams = false;
      if (!alttp_visuals)
        armos_play_slam();
    }
  }

  for (var i = 0; i < armos_count; i++) {
    if (instance_exists(armos_inst[i]) && armos_status[i])
      armos_inst[i].z = z;
  }
}

/// @function armos_step_formation()
/// @desc Moves the places of the knights, and starts the next formation when it is time.
/// @self Id.Instance
function armos_step_formation() {
  if (formation_frames > 0)
    formation_frames--;

  switch (formation) {
    case ARMOS_FORMATION.GATHER:
      if (armos_are_in_place())
        armos_next_formation(ARMOS_ALTTP_TURN_TIME);
      break;

    case ARMOS_FORMATION.TURN:
    case ARMOS_FORMATION.TURN_SMALL:
      if (formation_frames == 0)
        armos_next_formation(0);
      armos_turn_circle();
      break;

    case ARMOS_FORMATION.SHRINK:
      formation_radius--;
      if (formation_radius <= ARMOS_ALTTP_RADIUS_MIN)
        armos_next_formation(ARMOS_ALTTP_TURN_SMALL_TIME);
      armos_turn_circle();
      break;

    case ARMOS_FORMATION.GROW:
      formation_radius++;
      if (formation_radius >= ARMOS_ALTTP_RADIUS_MAX)
        armos_next_formation(ARMOS_ALTTP_LINE_UP_DELAY);
      armos_turn_circle();
      break;

    case ARMOS_FORMATION.LINE_UP:
      if (formation_frames > 0)
        break;

      armos_leave_places();
      for (var i = 0; i < armos_count; i++) {
        armos_set_place(i, room_x + global.armos_line_x[i], room_y + ARMOS_ALTTP_MARCH_Y_START);
      }
      armos_next_formation(ARMOS_ALTTP_MARCH_DELAY);
      formation_march_y = ARMOS_ALTTP_MARCH_Y_START;
      break;

    case ARMOS_FORMATION.MARCH:
      if (formation_frames > 0)
        break;

      formation_march_y++;
      if (formation_march_y < ARMOS_ALTTP_MARCH_Y_END) {
        for (var i = 0; i < armos_count; i++) {
          armos_set_place(i, room_x + global.armos_line_x[i], room_y + formation_march_y);
        }
      } else {
        formation = ARMOS_FORMATION.GATHER;
        formation_turn = -formation_turn;
        armos_leave_places();
        armos_turn_circle();
      }
      break;
  }
}

/// @function armos_next_formation(_frames)
/// @desc Goes on with the next formation.
/// @self Id.Instance
/// @param {Real} _frames Time limit of that formation, or the delay before it starts
function armos_next_formation(_frames) {
  formation++;
  formation_frames = _frames;
}

/// @function armos_turn_circle()
/// @desc Turns the circle by one step and gives each knight its place on it.
/// @self Id.Instance
function armos_turn_circle() {
  formation_angle = (formation_angle + formation_turn + ARMOS_ALTTP_ANGLES) mod ARMOS_ALTTP_ANGLES;

  for (var i = 0; i < armos_count; i++) {
    var _angle = (formation_angle + global.armos_circle_angles[i]) * 360 / ARMOS_ALTTP_ANGLES;
    armos_set_place(i, room_x + ARMOS_ALTTP_CIRCLE_X + round(formation_radius * dsin(_angle)),
      room_y + ARMOS_ALTTP_CIRCLE_Y + round(formation_radius * dcos(_angle)));
  }
}

/// @function armos_set_place(_index, _x, _y)
/// @desc Tells a knight where its place in the formation is.
/// @self Id.Instance
/// @param {Real} _index Number of the knight, from 0 to 5
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
function armos_set_place(_index, _x, _y) {
  if (!instance_exists(armos_inst[_index]))
    exit;

  armos_inst[_index].waypoint_x = _x;
  armos_inst[_index].waypoint_y = _y;
}

/// @function armos_are_in_place()
/// @desc Checks whether all living knights reached their places.
/// @self Id.Instance
/// @return {Bool} True if they did
function armos_are_in_place() {
  for (var i = 0; i < armos_count; i++) {
    if (instance_exists(armos_inst[i]) && armos_status[i] && !armos_inst[i].is_in_place)
      return false;
  }
  return true;
}

/// @function armos_leave_places()
/// @desc Makes all knights walk to their places again, instead of moving along with them.
function armos_leave_places() {
  with (obj_boss_armos)
    is_in_place = false;
}

/// @function armos_follow_formation()
/// @desc Moves a knight to its place, and along with it once it is there. A hit throws it out of its place.
/// @self Id.Instance
function armos_follow_formation() {
  if (state != ENEMY_STATE.JUMPING) {
    is_in_place = false;
    exit;
  }

  if (is_in_place) {
    x = waypoint_x;
    obj_set_y(waypoint_y);
    vx = 0;
    vy = 0;
    exit;
  }

  var _distance_x = waypoint_x - floor(x);
  var _distance_y = waypoint_y - floor(y_base);
  var _velocity = enemy_steer(_distance_x, _distance_y, ENEMY_SUBPIXELS);
  vx = _velocity.vx / ENEMY_SUBPIXELS;
  vy = _velocity.vy / ENEMY_SUBPIXELS;
  is_in_place = (abs(_distance_x) < 2 && abs(_distance_y) < 2);
}

/// @function armos_start_red()
/// @desc Turns the last knight red, with all of its energy back.
/// @self Id.Instance
function armos_start_red() {
  var _inst = noone;
  for (var i = 0; i < armos_count; i++) {
    if (instance_exists(armos_inst[i]) && armos_status[i])
      _inst = armos_inst[i];
  }

  // It may have been defeated at almost the same time as the one before it
  if (_inst == noone || _inst.energy <= ENEMY_ENERGY_CONSIDERED_DEAD)
    exit;

  state = ENEMY_STATE.SHOOTING;
  vz = 0;
  last_armos_inst = _inst;

  with (last_armos_inst) {
    enemy_set_energy(global.enemy_data[object_index].energy_index);
    image_index = 1;
    if (state == ENEMY_STATE.JUMPING) { // Otherwise, its Step event does this after it was knocked back
      enemy_update_state(ENEMY_STATE.SHOOTING);
      vx = 0;
      vy = 0;
    }
  }
}

/// @function armos_step_red()
/// @desc Makes the red knight fly at Link, hover and slam down. It can only hurt and be hurt between slamming down
/// and jumping again.
/// @self Id.Instance
function armos_step_red() {
  if (red_frames > 0)
    red_frames--;

  if (last_armos_inst.state == ENEMY_STATE.KNOCK_BACK) {
    red_step = ARMOS_RED.WAIT;
    exit;
  }

  switch (red_step) {
    case ARMOS_RED.WAIT:
      if (red_frames == 0 && z == 0)
        armos_red_jump();
      break;

    case ARMOS_RED.JUMP:
      vz += ARMOS_RED_LIFT;
      if (armos_red_is_near_target()) {
        last_armos_inst.vx = 0;
        last_armos_inst.vy = 0;
        red_step = ARMOS_RED.HOVER;
        red_frames = ARMOS_RED_HOVER_TIME;
      }
      break;

    case ARMOS_RED.HOVER:
      vz = 0;
      if (red_frames == 0)
        red_step = ARMOS_RED.SLAM;
      break;

    case ARMOS_RED.SLAM:
      vz = -ARMOS_RED_SLAM_SPEED;
      red_slams = true;
      red_step = ARMOS_RED.WAIT;
      red_frames = ARMOS_RED_WAIT_TIME;
      last_armos_inst.hit_allowed = true;
      last_armos_inst.can_hurt_link = true;

      // In the original, it can already be heard before it lands
      if (alttp_visuals)
        armos_play_slam();
      else
        sound_play(SND_FALL, false, 1, 1, 0);
      break;
  }
}

/// @function armos_red_jump()
/// @desc Makes the red knight jump to where Link is now.
/// @self Id.Instance
function armos_red_jump() {
  red_target_x = floor(obj_link.x);
  red_target_y = floor(obj_link.y);
  red_step = ARMOS_RED.JUMP;
  vz = ARMOS_RED_JUMP_SPEED;

  with (last_armos_inst) {
    // The original aims a bit below Link
    var _velocity = enemy_steer(other.red_target_x - floor(x), other.red_target_y + 8 - floor(y_base), ARMOS_RED_SPEED);
    vx = _velocity.vx / ENEMY_SUBPIXELS;
    vy = _velocity.vy / ENEMY_SUBPIXELS;
    hit_allowed = false;
    hit_allowed_timer = 0; // An earlier hit must not allow hits again while it flies
    can_hurt_link = false;
  }

  if (alttp_visuals)
    sound_play(SND_FALL, false, 1, 1, 0);
}

/// @function armos_red_is_near_target()
/// @desc Checks whether the red knight is above its target, or a wall is in its way.
/// @self Id.Instance
/// @return {Bool} True if it has to stop
function armos_red_is_near_target() {
  if (last_armos_inst.wall_collide_x || last_armos_inst.wall_collide_y)
    return true;

  return abs(red_target_x - last_armos_inst.x) <= ARMOS_RED_REACH
    && abs(red_target_y - last_armos_inst.y_base) <= ARMOS_RED_REACH;
}

/// @function armos_play_stomp()
/// @desc Plays the landing of the knights. The screen does not shake in A Link to the Past.
/// @self Id.Instance
function armos_play_stomp() {
  sound_play(SND_DOOR_CLOSE);

  if (!alttp_visuals) {
    obj_camera.alarm[0] = 4; // Shake timer
    obj_camera.shake_amount = 0.8;
  }
}

/// @function armos_play_slam()
/// @desc Plays the slam of the red knight and shakes the screen.
/// @self Id.Instance
function armos_play_slam() {
  if (alttp_visuals) {
    sound_play(SND_BOMB_BLOW, false, 1, 1, 0);
    obj_camera.start_bonk_shake(false, ARMOS_RED_SHAKE_TIME, ARMOS_RED_SHAKE);
  } else {
    obj_camera.alarm[0] = 6; // Shake timer
    obj_camera.shake_amount = 1.2;
    sound_play(SND_DOOR_CLOSE);
  }
}

/// @function armos_get_shake_offset()
/// @desc Returns how far a knight is shaken while it wakes up. In A Link to the Past, every other one shakes the
/// other way.
/// @self Id.Instance
/// @return {Real} Horizontal offset in pixels
function armos_get_shake_offset() {
  var _offset = obj_boss_armos_c.shake_offset;
  return obj_boss_armos_c.alttp_visuals && section_index mod 2 == 1 ? -_offset : _offset;
}

/// @function armos_draw_shadow_alttp(_x)
/// @desc Draws the shadow of a knight. Its halves move together the higher the knight is.
/// @self Id.Instance
/// @param {Real} _x X position of the knight
function armos_draw_shadow_alttp(_x) {
  var _inset = min(z, 32) div 8;
  var _half_w = sprite_get_xoffset(spr_shadow_armos);
  var _w = _half_w - _inset;
  var _h = sprite_get_height(spr_shadow_armos);
  var _y = y_base - sprite_get_yoffset(spr_shadow_armos);

  draw_sprite_part(spr_shadow_armos, 0, 0, 0, _w, _h, _x - _w, _y);
  draw_sprite_part(spr_shadow_armos, 0, _half_w + _inset, 0, _w, _h, _x, _y);
}

/// @function armos_draw_explosion_alttp()
/// @desc Draws a knight breaking into four parts that burst.
/// @self Id.Instance
function armos_draw_explosion_alttp() {
  var _image = 0;
  while (_image < array_length(global.armos_explosion_ends) - 1 && frame >= global.armos_explosion_ends[_image]) {
    _image++;
  }
  var _distance = global.armos_explosion_distances[_image];
  var _color_image = (is_red ? 1 : 0);
  var _burst_image = _image - 1 + _color_image * 4;

  pixel_render(true, true, false, noone, 0, false, 0);
  for (var i = 0; i < 4; i++) {
    var _side_x = (i mod 2 == 0 ? -1 : 1);
    var _side_y = (i div 2 == 0 ? -1 : 1);
    var _x = middle_x + _side_x * _distance;
    var _y = middle_y + _side_y * _distance;

    if (_image == 0)
      draw_sprite_part(spr_boss_armos, _color_image, (i mod 2) * 16, (i div 2) * 16, 16, 16, _x - 8, _y - 8);
    else
      draw_sprite_ext(spr_boss_armos_explosion_alttp, _burst_image, _x, _y, -_side_x, -_side_y, 0, c_white, 1);
  }
  shader_reset();
}
