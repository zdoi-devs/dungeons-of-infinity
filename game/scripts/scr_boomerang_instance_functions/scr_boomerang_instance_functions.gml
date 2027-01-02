// Feather disable GM2064

/// @function boomerang_start_alttp()
/// @desc Sets up a boomerang that flies like in A Link to the Past. Call it at the end of the Create event, once
/// the boomerang is in Link's hand and its velocity shows where he throws it.
/// @self Id.Instance
function boomerang_start_alttp() {
  throw_x = sign(round(vx));
  throw_y = sign(round(vy));
  fly_speed = (throw_x != 0 && throw_y != 0 ? BOOMERANG_SPEED_DIAGONAL : BOOMERANG_SPEED);
  vx = throw_x * fly_speed / ENEMY_SUBPIXELS;
  vy = throw_y * fly_speed / ENEMY_SUBPIXELS;
  frame = 0;

  // The position in Link's hand is that of the image, which is the mirrored one if he faces up or right
  var _hand_image = (flip ? 1 : 0);
  x -= global.boomerang_image_x[_hand_image];
  obj_set_y(y_base - global.boomerang_image_y[_hand_image]);
  flip = false;

  var _is_mirrored = (throw_y == 0 ? throw_x > 0 : throw_y < 0 && throw_x >= 0);
  image_index = (_is_mirrored ? 1 : 0);
}

/// @function boomerang_release_alttp()
/// @desc Lets the boomerang fly out of Link's hand.
/// @self Id.Instance
function boomerang_release_alttp() {
  var _distance_x = throw_x * 8;
  var _distance_y = throw_y * 8;
  if (throw_x == 0)
    _distance_y = (throw_y < 0 ? -16 : 6);

  // The middle of Link's body is 5 pixels above his position
  x = floor(obj_link.x) + _distance_x;
  obj_set_y(floor(obj_link.y) - 5 + _distance_y);

  sound_inst = sound_play(SND_BOOMERANG, true);
  thrown = true;

  with (obj_link)
    image_speed = BOOMERANG_LINK_IMAGE_SPEED;
}

/// @function boomerang_step_alttp()
/// @desc Moves the boomerang like the red one of A Link to the Past: it flies at a constant speed until it hits
/// something or reaches the edge of the screen, and then comes back through walls. Call
/// boomerang_check_turn_alttp() afterwards.
/// @self Id.Instance
function boomerang_step_alttp() {
  if (!thrown) {
    if (obj_link.image_index < 1)
      exit;
    boomerang_release_alttp();
  }

  sound_update_pan(sound_inst);
  frame++;

  // It spins counterclockwise, unless it is thrown to the right
  if (frame mod BOOMERANG_IMAGE_TIME == 0)
    image_index = (floor(image_index) + (throw_x > 0 ? 1 : 3)) mod 4;

  if (frame mod BOOMERANG_SPARKLE_DELAY == 0)
    boomerang_create_sparkle();

  if (returning)
    boomerang_aim_at_link();

  x += vx;
  obj_set_y(y_base + vy);

  var _hit_inst = check_projectile_collision(floor_level);

  if (returning) {
    if (boomerang_is_caught())
      instance_destroy(id);
    exit;
  }

  if (_hit_inst != noone && _hit_inst.object_index != obj_bush && _hit_inst.object_index != obj_pot)
    returning = true;
}

/// @function boomerang_check_turn_alttp()
/// @desc Turns the boomerang around at walls and at the edge of the screen. Call it while it flies away from Link,
/// after the parent event, which checks for walls.
/// @self Id.Instance
function boomerang_check_turn_alttp() {
  if (wall_collided) {
    instance_create_layer(x, y_base, "ObjsHigher_" + get_floor_level_string(obj_link.floor_level), obj_wall_hit,
      { play_sound: true });
    returning = true;
  } else if (frame >= BOOMERANG_FLY_TIME || boomerang_is_at_screen_edge()) {
    returning = true;
  }
}

/// @function boomerang_aim_at_link()
/// @desc Points the velocity of the boomerang at Link.
/// @self Id.Instance
function boomerang_aim_at_link() {
  var _distance_x = floor(obj_link.x) - floor(x);
  var _distance_y = floor(obj_link.y) - 5 - floor(y_base);
  var _is_far = (max(abs(_distance_x), abs(_distance_y)) >= BOOMERANG_FAR_DISTANCE);

  var _velocity = enemy_steer(_distance_x, _distance_y, _is_far ? BOOMERANG_SPEED_FAR : fly_speed);
  vx = _velocity.vx / ENEMY_SUBPIXELS;
  vy = _velocity.vy / ENEMY_SUBPIXELS;
}

/// @function boomerang_is_caught()
/// @desc Checks whether the middle of the boomerang is inside the 16x24 pixels of Link's sprite.
/// @self Id.Instance
/// @return {Bool} True if Link catches it
function boomerang_is_caught() {
  var _left = floor(obj_link.x) - 8;
  var _top = floor(obj_link.y) - 21;
  return point_in_rectangle(floor(x), floor(y_base), _left, _top, _left + 15, _top + 23);
}

/// @function boomerang_is_at_screen_edge()
/// @desc Checks whether the boomerang reached the edge of the screen on the side it was thrown to.
/// @self Id.Instance
/// @return {Bool} True if it has to turn around
function boomerang_is_at_screen_edge() {
  return (throw_x < 0 && x - 8 < obj_camera.X) || (throw_x > 0 && x + 8 > obj_camera.X2)
    || (throw_y < 0 && y_base - 8 < obj_camera.Y) || (throw_y > 0 && y_base + 8 > obj_camera.Y2);
}

/// @function boomerang_create_sparkle()
/// @desc Leaves a sparkle behind, the same one as on Link's sword while he charges it.
/// @self Id.Instance
function boomerang_create_sparkle() {
  var _sparkle_x = x + irandom_range(-2, 5);
  var _sparkle_y = y_base + irandom_range(-6, 9);
  with (instance_create_layer(_sparkle_x, _sparkle_y, layer, obj_sparkle))
    obj_set_image_speed(BOOMERANG_SPARKLE_IMAGE_SPEED);
}
