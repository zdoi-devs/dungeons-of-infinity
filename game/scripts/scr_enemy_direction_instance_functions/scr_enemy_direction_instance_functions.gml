// Feather disable GM2064

/// @function enemy_wall_collision_new_dir(_orientation)
/// @desc Picks a new direction after walking into a wall, avoiding the sides that are blocked too.
/// @self Id.Instance
/// @param {Real} _orientation Axis the enemy was moving on (HORIZONTAL or VERTICAL)
/// @return {Real} Direction macro
function enemy_wall_collision_new_dir(_orientation) {
  var _dir1, _dir2, _dir3, _dir4, _wall1, _wall2;
  switch (_orientation) {
    case HORIZONTAL:
      _dir1 = DIR_LEFT;
      _dir2 = DIR_RIGHT;
      _dir3 = DIR_UP;
      _dir4 = DIR_DOWN;
      _wall1 = obj_collision(x, y - 6, obj_wall, floor_level);
      _wall2 = obj_collision(x, y + 6, obj_wall, floor_level);
      break;
    case VERTICAL:
      _dir1 = DIR_UP;
      _dir2 = DIR_DOWN;
      _dir3 = DIR_LEFT;
      _dir4 = DIR_RIGHT;
      _wall1 = obj_collision(x - 6, y, obj_wall, floor_level);
      _wall2 = obj_collision(x + 6, y, obj_wall, floor_level);
      break;
  }

  var _opposite_dir = (dir == _dir1 ? _dir2 : _dir1);
  if (_wall1 == noone && _wall2 == noone)
    return choose(_dir3, _dir4, _opposite_dir);
  else if (_wall1 == noone && _wall2 != noone)
    return choose(_dir3, _opposite_dir);
  else if (_wall1 != noone && _wall2 == noone)
    return choose(_dir4, _opposite_dir);
  else
    return _opposite_dir;
}

/// @function leever_update_dir()
/// @desc Aims the Leever at Link, or in a random direction if he is invisible.
/// @self Id.Instance
function leever_update_dir() {
  dir = obj_link.cape ? irandom(359) : point_direction(x, y, obj_link.x, obj_link.y);
}

/// @function chicken_pick_new_dir()
/// @desc Sends the chicken in a random direction.
/// @self Id.Instance
function chicken_pick_new_dir() {
  _dir = irandom(359);
  vx = lengthdir_x(travel_speed, _dir);
  vy = lengthdir_y(travel_speed, _dir);
  dir = chicken_get_dir();
}

/// @function chicken_set_scared()
/// @desc Scares the chicken: it cries and flaps faster.
/// @self Id.Instance
function chicken_set_scared() {
  scared = true;
  obj_set_image_speed(1);
  sound_play(SND_CHICKEN);
}

/// @function chicken_get_dir()
/// @desc Returns the side the chicken should face.
/// @self Id.Instance
/// @return {Real} 1 for right, -1 for left
function chicken_get_dir() {
  return vx >= 0 ? 1 : -1;
}

/// @function helmasaur_update_dir()
/// @desc Aims the Helmasaur's charge at Link.
/// @self Id.Instance
function helmasaur_update_dir() {
  charge_angle = point_direction(x, y, obj_link.x, obj_link.y);
}

/// @function helmasaur_step_alttp()
/// @desc Makes the Helmasaur slide towards Link like in A Link to the Past. It looks to where it is going, which
/// is not always where Link is.
/// @self Id.Instance
function helmasaur_step_alttp() {
  var _link_is_hidden = (obj_link.cape || obj_link.in_door_full);
  if (slide_frame mod HELMASAUR_TURN_DELAY == 0 && !_link_is_hidden) {
    if (abs(slide_vx) >= abs(slide_vy))
      dir = (slide_vx < 0 ? DIR_LEFT : DIR_RIGHT);
    else
      dir = (slide_vy < 0 ? DIR_UP : DIR_DOWN);

    enemy_update_sprite(state);
  }

  enemy_slide_to_link(y - 2, HELMASAUR_MAX_SPEED, HELMASAUR_ACCEL_DELAY);
}

/// @function enemy_slide_start()
/// @desc Sets up the variables of enemy_slide_to_link(). Call it once, in the Create event.
/// @self Id.Instance
function enemy_slide_start() {
  slide_frame = irandom(ENEMY_SLIDE_AIM_DELAY - 1);
  slide_vx = 0;
  slide_vy = 0;
  slide_target_vx = 0;
  slide_target_vy = 0;
}

/// @function enemy_slide_to_link(_middle_y, _max_speed, _accel_delay)
/// @desc Slides towards Link like some enemies of A Link to the Past: they aim at him from time to time, and
/// speed up and brake slowly. Call it once per frame.
/// @self Id.Instance
/// @param {Real} _middle_y Y position of the middle of the enemy
/// @param {Real} _max_speed Full speed in 1/16 pixels per frame
/// @param {Real} _accel_delay Frames until the speed changes by 1/16 pixel per frame
function enemy_slide_to_link(_middle_y, _max_speed, _accel_delay) {
  // Any wall stops the vertical movement, but only walls at the sides stop the horizontal one
  if (wall_collide_x)
    slide_vx = 0;
  if (wall_collide_x || wall_collide_y)
    slide_vy = 0;

  var _link_is_hidden = (obj_link.cape || obj_link.in_door_full);
  if (_link_is_hidden) {
    slide_target_vx = 0;
    slide_target_vy = 0;
  } else if (slide_frame mod ENEMY_SLIDE_AIM_DELAY == 0) {
    // The middle of Link's body is 5 pixels above his position
    var _target = enemy_steer(floor(obj_link.x) - floor(x), floor(obj_link.y) - 5 - floor(_middle_y), _max_speed);
    slide_target_vx = _target.vx;
    slide_target_vy = _target.vy;
  }

  if (slide_frame mod _accel_delay == 0) {
    if (_link_is_hidden) {
      slide_vx -= sign(slide_vx);
      slide_vy -= sign(slide_vy);
    } else {
      // The speed never rests on the target: it goes back and forth around it, as in the original
      slide_vx += (slide_vx < slide_target_vx ? 1 : -1);
      slide_vy += (slide_vy < slide_target_vy ? 1 : -1);
    }
  }

  vx = slide_vx / ENEMY_SUBPIXELS;
  vy = slide_vy / ENEMY_SUBPIXELS;

  slide_frame++;
}

/// @function hinox_update_dir(_dir, _speed)
/// @desc Turns the Hinox and starts the timer for its next turn.
/// @self Id.Instance
/// @param {Real} _dir Direction macro (DIR_UP, DIR_DOWN, DIR_LEFT or DIR_RIGHT)
/// @param {Real} _speed Speed in pixels per frame
function hinox_update_dir(_dir, _speed) {
  dir = _dir;
  travel_speed = _speed;
  enemy_update_sprite(state);
  enemy_update_v(travel_speed);

  alarm[0] = irandom_range(40, 100);
}

/// @function hoarder_step_alttp()
/// @desc Makes the Hoarder run away from Link in straight lines like in A Link to the Past. When it runs into a
/// wall, it takes a random diagonal for a while.
/// @self Id.Instance
function hoarder_step_alttp() {
  if (wall_time > 0)
    wall_time--;

  var _hits_wall = (wall_collide_x || wall_collide_y);
  if (_hits_wall)
    wall_time = HOARDER_WALL_TIME;

  var _turns = (frame mod HOARDER_TURN_DELAY == 0 && wall_time <= 0);
  if (_hits_wall || (_turns && obj_link.cape)) {
    flee_vx = choose(-HOARDER_FLEE_SPEED, HOARDER_FLEE_SPEED);
    flee_vy = choose(-HOARDER_FLEE_SPEED, HOARDER_FLEE_SPEED);
  } else if (_turns) {
    // The middle of Link's body is 5 pixels above his position, and the middle of the Hoarder 3 pixels
    var _to_link = enemy_steer(floor(obj_link.x) - floor(x), floor(obj_link.y) - 5 - floor(y - 3), HOARDER_FLEE_SPEED);
    flee_vx = -_to_link.vx;
    flee_vy = -_to_link.vy;
  }

  vx = flee_vx / ENEMY_SUBPIXELS;
  vy = flee_vy / ENEMY_SUBPIXELS;

  frame++;
}

/// @function hoarder_update_dir()
/// @desc Aims the Hoarder at Link when he is close and visible, or lets it wander otherwise.
/// @self Id.Instance
function hoarder_update_dir() {
  if (distance_to_object(obj_link) <= 56 && !obj_link.cape) {
    charge_angle = point_direction(x, y, obj_link.x, obj_link.y);
  } else {
    charge_angle = irandom_range(angle - 90, angle + 90);
    travel_speed = normal_speed;
  }

  charge_angle = angle_check(charge_angle);

  alarm[0] = irandom_range(change_dir_delay_min, change_dir_delay_max);
}

/// @function octorok_update_dir(_dir)
/// @desc Turns the Octorok and updates its sprite and velocity.
/// @self Id.Instance
/// @param {Real} _dir Direction macro (DIR_UP, DIR_DOWN, DIR_LEFT or DIR_RIGHT)
function octorok_update_dir(_dir) {
  dir = _dir;
  enemy_update_sprite(state);
  enemy_update_v(travel_speed);
}

/// @function popo_step_alttp()
/// @desc Makes the Popo act like in A Link to the Past: it rests, wiggles on the spot, then moves in small jerks in one
/// of 16 directions until the time is up or it runs into a wall.
/// @self Id.Instance
function popo_step_alttp() {
  vx = 0;
  vy = 0;
  if (popo_frames > 0)
    popo_frames--;

  switch (popo_step) {
    case POPO_STEP.REST:
      if (popo_frames == 0) {
        popo_step = POPO_STEP.WIGGLE;
        popo_frames = POPO_WIGGLE_TIME;
      }
      break;

    case POPO_STEP.WIGGLE:
      if (popo_frames == 0) {
        popo_step = POPO_STEP.MOVE;
        popo_frames = irandom_range(POPO_MOVE_TIME_MIN, POPO_MOVE_TIME_MAX);
        angle = irandom(15);
      }
      break;

    case POPO_STEP.MOVE:
      if (popo_frames == 0 || wall_collide_x || wall_collide_y) {
        popo_step = POPO_STEP.REST;
        popo_frames = POPO_REST_TIME;
      } else if (popo_frames mod jerk_delay == 0) {
        vx = global.enemy_circle_speed_x[angle] * POPO_JERK_DISTANCE / ENEMY_SUBPIXELS;
        vy = global.enemy_circle_speed_y[angle] * POPO_JERK_DISTANCE / ENEMY_SUBPIXELS;
      }
      break;
  }
}

/// @function popo_update_image()
/// @desc Picks the image of the Popo like in A Link to the Past. It wiggles at half the speed while it rests.
/// @self Id.Instance
function popo_update_image() {
  var _is_resting = (alttp_logic ? popo_step == POPO_STEP.REST : state == ENEMY_STATE.STANDING);

  image_frame += (_is_resting ? 1 : POPO_IMAGE_TIME_REST / POPO_IMAGE_TIME);
  image_step = (image_frame div POPO_IMAGE_TIME_REST) mod array_length(global.popo_images);
}

/// @function rat_update_dir(_dir)
/// @desc Turns the rat and starts the timer for its next turn.
/// @self Id.Instance
/// @param {Real} _dir Direction macro (DIR_UP, DIR_DOWN, DIR_LEFT or DIR_RIGHT)
function rat_update_dir(_dir) {
  dir = _dir;
  enemy_update_sprite(state);
  enemy_update_v(walk_speed);
  alarm[0] = irandom_range(30, 120);
}

/// @function rope_update_dir(_dir)
/// @desc Turns the Rope and starts the timer for its next turn. It moves faster while chasing.
/// @self Id.Instance
/// @param {Real} _dir Direction macro (DIR_UP, DIR_DOWN, DIR_LEFT or DIR_RIGHT)
function rope_update_dir(_dir) {
  dir = _dir;
  enemy_update_sprite(state);
  enemy_update_v(state == ENEMY_STATE.WALKING ? walk_speed : run_speed);
  alarm[0] = irandom_range(30, 120);
}

/// @function skeleton_update_dir(_dir)
/// @desc Turns the skeleton together with its head.
/// @self Id.Instance
/// @param {Real} _dir Direction macro (DIR_UP, DIR_DOWN, DIR_LEFT or DIR_RIGHT)
function skeleton_update_dir(_dir) {
  dir = _dir;
  head_dir = dir;
  enemy_update_sprite(state);
  enemy_update_v(walk_speed);
}

/// @function snap_dragon_update_dir(_dir)
/// @desc Sends the Snap Dragon along the diagonal that belongs to a direction.
/// @self Id.Instance
/// @param {Real} _dir Direction macro (DIR_UP, DIR_DOWN, DIR_LEFT or DIR_RIGHT)
function snap_dragon_update_dir(_dir) {
  dir = _dir;
  enemy_update_sprite(state);
  switch (dir) {
    case DIR_LEFT:
      vx = -travel_speed;
      vy = -travel_speed;
      break;
    case DIR_RIGHT:
      vx = travel_speed;
      vy = travel_speed;
      break;
    case DIR_UP:
      vx = travel_speed;
      vy = -travel_speed;
      break;
    case DIR_DOWN:
      vx = -travel_speed;
      vy = travel_speed;
      break;
  }
}

/// @function tektite_update_dir(_dir)
/// @desc Sends the Tektite along the diagonal that belongs to a direction.
/// @self Id.Instance
/// @param {Real} _dir Direction macro (DIR_UP, DIR_DOWN, DIR_LEFT or DIR_RIGHT)
function tektite_update_dir(_dir) {
  dir = _dir;

  switch (dir) {
    case DIR_LEFT:
      vx = -travel_speed;
      vy = -travel_speed;
      break;
    case DIR_RIGHT:
      vx = travel_speed;
      vy = travel_speed;
      break;
    case DIR_UP:
      vx = travel_speed;
      vy = -travel_speed;
      break;
    case DIR_DOWN:
      vx = -travel_speed;
      vy = travel_speed;
      break;
  }
}

/// @function bari_update_dir(_new_a, _new_dir)
/// @desc Starts a new circle for the Bari to float along.
/// @self Id.Instance
/// @param {Real} _new_a Angle on the circle to start from
/// @param {Real} _new_dir Way around the circle (1 or -1)
function bari_update_dir(_new_a, _new_dir) {
  circle_r = irandom_range(6, 12) * (Type = 1 ? 1.5 : 1);
  circle_a = _new_a;
  circle_v = choose(1, 1.25, 1.5, 1.75, 2) * (Type = 1 ? 1.5 : 1);
  circle_x = x + lengthdir_x(circle_r, circle_a);
  circle_y = y + lengthdir_y(circle_r, circle_a);
  circle_dir = _new_dir;
  alarm[1] = irandom_range(20, 120);
}

/// @function bari_step_alttp()
/// @desc Makes the Bari drift in curves like in A Link to the Past. It goes on turning while it gives off shocks.
/// @self Id.Instance
function bari_step_alttp() {
  frame++;

  if (frame mod BARI_TURN_DELAY == 0) {
    angle = (angle + turn_dir + 16) mod 16;
    if (irandom(3) == 0)
      turn_dir = -turn_dir;
  }

  var _moves = (!can_shock && frame mod BARI_MOVE_DELAY == 0);
  vx = (_moves ? global.enemy_circle_speed_x[angle] / ENEMY_SUBPIXELS : 0);
  vy = (_moves ? global.enemy_circle_speed_y[angle] / ENEMY_SUBPIXELS : 0);
}

/// @function buzz_update_dir(_dir)
/// @desc Turns the Buzz and updates its sprite and velocity.
/// @self Id.Instance
/// @param {Real} _dir Direction macro (DIR_UP, DIR_DOWN, DIR_LEFT or DIR_RIGHT)
function buzz_update_dir(_dir) {
  dir = _dir;
  enemy_update_sprite(state);
  enemy_update_v(travel_speed);
}

/// @function buzz_step_alttp()
/// @desc Makes the Buzz run and rest like in A Link to the Past. At a wall, it turns clockwise.
/// @self Id.Instance
function buzz_step_alttp() {
  move_frames--;
  if (move_frames <= 0) {
    is_running = !is_running;
    if (is_running) {
      move_frames = irandom_range(BUZZ_MOVE_TIME_MIN, BUZZ_MOVE_TIME_MAX);
      travel_speed = BUZZ_MOVE_SPEED;
      enemy_update_state(ENEMY_STATE.WALKING);
      buzz_update_dir(random_dir());
    } else {
      move_frames = BUZZ_REST_TIME;
      enemy_update_state(ENEMY_STATE.STANDING);
    }
    exit;
  }

  if (!is_running)
    exit;

  // The parent's Step event changes the speed at walls and after hits, so set it every frame
  buzz_update_dir(wall_collide_x || wall_collide_y ? buzz_get_next_dir() : dir);
}

/// @function buzz_get_next_dir()
/// @desc Returns the direction to the right of where the Buzz is going.
/// @self Id.Instance
/// @return {Real} Direction macro
function buzz_get_next_dir() {
  switch (dir) {
    case DIR_RIGHT:
      return DIR_DOWN;
    case DIR_DOWN:
      return DIR_LEFT;
    case DIR_LEFT:
      return DIR_UP;
  }
  return DIR_RIGHT;
}

/// @function buzz_update_image()
/// @desc Picks the image of the Buzz like in A Link to the Past: it wags its body while it moves, and is still
/// otherwise.
/// @self Id.Instance
function buzz_update_image() {
  frame++;

  // Images 1 and 3 have the body to one side and the other
  if (state == ENEMY_STATE.WALKING)
    image_index = ((frame div BUZZ_IMAGE_TIME) mod 2 == 0 ? 1 : 3);
  else
    image_index = 0;
}

/// @function buzz_blob_update_dir()
/// @desc Sends the Buzz Blob in a random direction and starts the timer for its next turn.
/// @self Id.Instance
function buzz_blob_update_dir() {
  vx = choose(-1, 0, 1) * travel_speed;
  vy = choose(-1, 0, 1) * travel_speed;
  alarm[0] = irandom_range(15, 90);
}

/// @function crab_update_dir()
/// @desc Sends the crab in a random direction. It is three times faster sideways.
/// @self Id.Instance
function crab_update_dir() {
  dir = random_dir();

  switch (dir) {
    case DIR_LEFT:
    case DIR_RIGHT:
      vx = choose(-1, 1) * travel_speed * 3;
      vy = 0;
      if (!alttp_visuals)
        obj_set_image_speed(1);
      break;

    case DIR_UP:
    case DIR_DOWN:
      vx = 0;
      vy = choose(-1, 1) * travel_speed;
      if (!alttp_visuals)
        obj_set_image_speed(0.5);
  }

  alarm[0] = irandom_range(30, 120);
}

/// @function crab_step_alttp()
/// @desc Makes the crab run like in A Link to the Past: in a random direction, until the time is up or it runs into
/// a wall.
/// @self Id.Instance
function crab_step_alttp() {
  move_frames--;
  if (move_frames <= 0 || wall_collide_x || wall_collide_y) {
    move_frames = irandom_range(CRAB_MOVE_TIME_MIN, CRAB_MOVE_TIME_MAX);
    dir = random_dir();
    if (!alttp_visuals)
      obj_set_image_speed(dir_to_x(dir) != 0 ? 1 : 0.5);
  }

  // The parent's Step event changes the speed at walls and after hits, so set it every frame
  vx = dir_to_x(dir) * CRAB_SPEED_SIDEWAYS;
  vy = dir_to_y(dir) * CRAB_SPEED_VERTICAL;
}

/// @function crab_update_image()
/// @desc Picks the image of the crab like in A Link to the Past. It wiggles four times faster sideways.
/// @self Id.Instance
function crab_update_image() {
  frame++;
  image_index = (frame div (dir_to_x(dir) != 0 ? CRAB_IMAGE_TIME_SIDEWAYS : CRAB_IMAGE_TIME_VERTICAL)) mod 2;
}

/// @function eyegore_update_dir(_dir)
/// @desc Turns the Eyegore and starts the timer for its next turn.
/// @self Id.Instance
/// @param {Real} _dir Direction macro (DIR_UP, DIR_DOWN, DIR_LEFT or DIR_RIGHT)
function eyegore_update_dir(_dir) {
  dir = _dir;

  enemy_update_sprite(state);

  enemy_update_v(walk_speed);

  alarm[0] = dir_time;
}

/// @function gibdo_update_dir(_dir)
/// @desc Turns the Gibdo and updates its sprite and velocity.
/// @self Id.Instance
/// @param {Real} _dir Direction macro (DIR_UP, DIR_DOWN, DIR_LEFT or DIR_RIGHT)
function gibdo_update_dir(_dir) {
  dir = _dir;
  enemy_update_sprite(state);
  enemy_update_v(walk_speed);
}

/// @function goriya_update_dir(_dir)
/// @desc Turns the Goriya and starts the timer for its next turn.
/// @self Id.Instance
/// @param {Real} _dir Direction macro (DIR_UP, DIR_DOWN, DIR_LEFT or DIR_RIGHT)
function goriya_update_dir(_dir) {
  dir = _dir;
  enemy_update_sprite(state);
  enemy_update_v(travel_speed);
  alarm[3] = irandom_range(30, 120);
}

/// @function goriya_step_alttp()
/// @desc Makes the Goriya mirror the directions that the player holds, like the Mimics of A Link to the Past. The
/// green one (Type 0) goes the other way up and down, and the red one (Type 1) also to the sides. Both stand still
/// while Link does or pushes against something.
/// @self Id.Instance
function goriya_step_alttp() {
  var _pad = 0;
  if (!obj_link.pushing_wall) {
    // Two opposite directions at once cancel each other out
    var _hold_x = input_check("right") - input_check("left");
    var _hold_y = input_check("down") - input_check("up");
    _pad += (_hold_x > 0 ? 1 : 0);
    _pad += (_hold_x < 0 ? 2 : 0);
    _pad += (_hold_y > 0 ? 4 : 0);
    _pad += (_hold_y < 0 ? 8 : 0);
  }

  vx = global.mimic_speed_x[Type][_pad] / ENEMY_SUBPIXELS;
  vy = global.mimic_speed_y[Type][_pad] / ENEMY_SUBPIXELS;

  if (vx == 0 && vy == 0) {
    image_speed = 0;
    exit;
  }

  var _dir;
  if (vy != 0)
    _dir = (vy < 0 ? DIR_UP : DIR_DOWN);
  else
    _dir = (vx < 0 ? DIR_LEFT : DIR_RIGHT);

  if (dir != _dir) {
    dir = _dir;
    enemy_update_sprite(state);
  }
}

/// @function kodongo_update_dir(_dir)
/// @desc Turns the Kodongo and updates its sprite and velocity.
/// @self Id.Instance
/// @param {Real} _dir Direction macro (DIR_UP, DIR_DOWN, DIR_LEFT or DIR_RIGHT)
function kodongo_update_dir(_dir) {
  dir = _dir;
  enemy_update_sprite(state);
  enemy_update_v(walk_speed);
}

/// @function poe_update()
/// @desc Moves the Poe along its looping path around the room.
/// @self Id.Instance
function poe_update() {
  vx = 1.3 * cos((2 * cycle_t) / room_factor_w) * t_dir;
  vy = 1.6 * sin((3 * cycle_t) / room_factor_h);

  cycle_t += t_inc;

  if (sprite_index == spr_enemy_floating_head) {
    var _angle = point_direction(0, 0, vx, vy) mod 360;
    image_index = floor(_angle / 30);
    dir = 1;
  } else {
    dir = vx < 0 ? -1 : 1;
  }
}

/// @function zol_update_dir()
/// @desc Aims the Zol at Link, or in a random direction if he is invisible, and picks how many hops it
/// makes.
/// @self Id.Instance
function zol_update_dir() {
  var _d = obj_link.cape ? irandom(359) : point_direction(x, y, obj_link.x, obj_link.y);
  dir_x = lengthdir_x(1, _d);
  dir_y = lengthdir_y(1, _d);
  look_dir = dir_x >= 0 ? 1 : -1;
  move_count = irandom_range(3, 8);
}
