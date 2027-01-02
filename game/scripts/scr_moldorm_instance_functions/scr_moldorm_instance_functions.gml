// Feather disable GM2064

/// @function moldorm_check_link_hit()
/// @desc Hurts Link when he touches this part of Moldorm. In A Link to the Past, only the head hurts him.
/// @self Id.Instance
function moldorm_check_link_hit() {
  if (obj_boss_moldorm.state == ENEMY_STATE.KILLED || obj_boss_moldorm.alttp_logic)
    exit;

  var _link_inst = instance_place(x, y, link_get_hurt_inst());
  if (_link_inst != noone) {
    with (obj_link) {
      link_hit(point_direction(other.x, other.y, x, y), 2, 12, 2.75);
    }
  }
}

/// @function moldorm_head_touches_link()
/// @desc Checks whether Link touches the head, with the areas that the "ALttP Hitbox" option asks for.
/// @self Id.Instance
/// @return {Bool} True if he does
function moldorm_head_touches_link() {
  if (global.alttp_hitbox)
    return collision_check_floor_level(floor_level, obj_link) && enemy_touches_link(obj_link.x, obj_link.y);

  return obj_collision(x, y, obj_link, floor_level) != noone;
}

/// @function moldorm_pixel_render()
/// @desc Starts the shader for drawing a part of Moldorm, with the colors of its current state.
/// @self Id.Instance
function moldorm_pixel_render() {
  if (obj_boss_moldorm.state == ENEMY_STATE.HIT || obj_boss_moldorm.state == ENEMY_STATE.KILLED) {
    pixel_render_dim(true, true, false, noone, 0, true, global.knock_back_colors[obj_boss_moldorm.knock_back_color_frame]);
  } else if (moldorm_is_red()) {
    pixel_render_dim(true, true, false, noone, 0, true, KNOCKBACK_RED);
  } else {
    pixel_render_dim(true, true, false, noone, 0, false, 0);
  }
}

/// @function moldorm_is_red()
/// @desc Checks whether Moldorm is drawn in red because it has little energy left. It is not in A Link to the Past.
/// @self Id.Instance
/// @return {Bool} True if it is
function moldorm_is_red() {
  with (obj_boss_moldorm) {
    if (alttp_visuals)
      return false;
    return alttp_logic ? speed_index == 1 : energy <= low_energy;
  }
  return false;
}

/// @function moldorm_update_skitter()
/// @desc Keeps the sound of Moldorm's legs playing, twice as often when it moves faster. When Link dies, all
/// sounds stop, so if he is revived, it has to start again.
/// @self Id.Instance
function moldorm_update_skitter() {
  var _skitter = speed_index == 0 ? SND_MOLDORM_SKITTER : SND_MOLDORM_SKITTER_FAST;
  if (sound == noone || sound.sound != _skitter || !sound_is_playing(sound)) {
    sound_finish(sound);
    sound = sound_play(_skitter, true);
  }
}

/// @function moldorm_init_alttp()
/// @desc Prepares the head to move like in A Link to the Past. It does not wait before it starts.
/// @self Id.Instance
function moldorm_init_alttp() {
  move_state = MOLDORM_MOVE.STRAIGHT;
  move_frames = 0; // Frames left in this state
  move_count = 0; // Turns since it last charged
  turn_dir = 1;

  trail_x = array_create(MOLDORM_TRAIL_SIZE, x);
  trail_y = array_create(MOLDORM_TRAIL_SIZE, y_base);

  flash_frames = 0;
  stun_frames = 0;
  tail_safe_frames = 0;
  death_frames = 0;

  enemy_update_state(ENEMY_STATE.WALKING);
}

/// @function moldorm_init_looks()
/// @desc Prepares what moldorm_step_looks() needs to animate Moldorm.
/// @self Id.Instance
function moldorm_init_looks() {
  angle = (alttp_logic ? 0 : enemy_dir_to_turn_angle(dir));
  frame = 0;
  trail_pos = 0; // Place of the head in its trail, which also picks the images
  squeeze_frames = 0;

  if (!alttp_visuals)
    exit;

  // moldorm_flip_sections() and moldorm_draw_head_alttp() pick the images
  obj_set_image_speed(0);
  for (var i = 0; i < array_length(body_inst); i++) {
    with (body_inst[i])
      obj_set_image_speed(0);
  }
}

/// @function moldorm_step_looks()
/// @desc Animates Moldorm like in A Link to the Past. Its images change twice as often when it moves faster.
/// @self Id.Instance
function moldorm_step_looks() {
  frame++;
  if (state == ENEMY_STATE.KILLED)
    exit;

  squeeze_frames = max(squeeze_frames - 1, 0);
  trail_pos = (trail_pos + 1 + speed_index) mod MOLDORM_TRAIL_SIZE;
  if (alttp_visuals)
    moldorm_flip_sections();
}

/// @function moldorm_squeeze_head()
/// @desc Shows that something has hit the head.
/// @self Id.Instance
function moldorm_squeeze_head() {
  if (alttp_visuals) {
    squeeze_frames = MOLDORM_HEAD_SQUEEZE_TIME;
  } else {
    sprite_index = spr_boss_moldorm_head_hit;
    alarm[4] = 30;
  }
}

/// @function moldorm_step_alttp()
/// @desc Runs the whole fight like in A Link to the Past. The parent's Step event has already moved the head.
/// @self Id.Instance
function moldorm_step_alttp() {
  vx = 0;
  vy = 0;

  // The boss is created together with the level, long before Link gets here
  if (global.current_room_index != room_index)
    exit;

  if (state == ENEMY_STATE.KILLED) {
    moldorm_step_looks();
    knock_back_color_frame = (knock_back_color_frame + 1) mod global.knock_back_color_frames;
    moldorm_step_death();
    exit;
  }

  move_frames = max(move_frames - 1, 0);
  tail_safe_frames = max(tail_safe_frames - 1, 0);

  speed_index = (energy < energy_max * MOLDORM_LOW_ENERGY ? 1 : 0);
  moldorm_update_skitter();

  // The sections also catch up with the head while it is stunned
  moldorm_step_looks();
  trail_x[trail_pos] = x;
  trail_y[trail_pos] = y_base;
  moldorm_place_sections();

  moldorm_check_link_bounce();

  if (stun_frames > 0) {
    moldorm_step_stun();
  } else {
    if (wall_collide_x || wall_collide_y) {
      angle = (angle + 8) mod 16;
      sound_play(SND_THUMP);
    }
    moldorm_step_move(MOLDORM_CHARGE_TURN);

    vx = global.moldorm_speeds[speed_index][angle] / ENEMY_SUBPIXELS;
    vy = global.moldorm_speeds[speed_index][(angle + 12) mod 16] / ENEMY_SUBPIXELS;
  }

  with (obj_boss_moldorm_tail)
    hit_allowed = (other.stun_frames == 0 && other.tail_safe_frames == 0);
}

/// @function moldorm_step_move(_charge_turn)
/// @desc Picks the angle of the head: straight, then turning to one side, and sometimes towards Link. Also used
/// by the Mini Moldorms.
/// @self Id.Instance
/// @param {Real} _charge_turn It turns towards Link every time it has turned this often
function moldorm_step_move(_charge_turn) {
  switch (move_state) {
    case MOLDORM_MOVE.STRAIGHT:
      if (move_frames > 0)
        break;

      move_count = (move_count + 1) mod _charge_turn;
      move_state = (move_count == 0 ? MOLDORM_MOVE.CHARGE : MOLDORM_MOVE.TURN);
      turn_dir = choose(-1, 1);
      move_frames = irandom_range(32, 63);
      break;

    case MOLDORM_MOVE.TURN:
      if (move_frames == 0) {
        move_state = MOLDORM_MOVE.STRAIGHT;
        move_frames = irandom_range(8, 23);
      } else if (move_frames mod MOLDORM_TURN_DELAY == 0) {
        angle = (angle + turn_dir + 16) mod 16;
      }
      break;

    case MOLDORM_MOVE.CHARGE:
      if (frame mod MOLDORM_TURN_DELAY != 0)
        break;

      // The middle of Link's body is 5 pixels above his position
      var _speed = enemy_steer(floor(obj_link.x) - floor(x), floor(obj_link.y) - 5 - floor(y), MOLDORM_CHARGE_SPEED);
      var _link_angle = enemy_get_turn_angle(_speed.vx, _speed.vy);
      if (_link_angle == angle) {
        move_state = MOLDORM_MOVE.STRAIGHT;
        move_frames = MOLDORM_CHARGE_TIME;
      } else {
        // Like in the original, this is not always the shorter way around
        angle += (_link_angle < angle ? -1 : 1);
      }
      break;
  }
}

/// @function moldorm_step_stun()
/// @desc Flashes and rolls its eyes until Moldorm moves on.
/// @self Id.Instance
function moldorm_step_stun() {
  stun_frames--;
  tail_safe_frames = MOLDORM_TAIL_SAFE_TIME;
  knock_back_color_frame = (knock_back_color_frame + 1) mod global.knock_back_color_frames;

  if (flash_frames > 0)
    flash_frames--;
  else
    state = ENEMY_STATE.IDLE;

  if (stun_frames == 0)
    state = ENEMY_STATE.WALKING;
}

/// @function moldorm_place_sections()
/// @desc Moves the sections to where the head has been.
/// @self Id.Instance
function moldorm_place_sections() {
  for (var i = 0; i < array_length(body_inst); i++) {
    if (!instance_exists(body_inst[i]))
      continue;

    var _place = (trail_pos - global.moldorm_section_delays[i] + MOLDORM_TRAIL_SIZE) mod MOLDORM_TRAIL_SIZE;
    with (body_inst[i]) {
      x = other.trail_x[_place];
      obj_set_y(other.trail_y[_place]);
    }
  }
}

/// @function moldorm_flip_sections()
/// @desc Flips the images of the sections back and forth like in A Link to the Past.
/// @self Id.Instance
function moldorm_flip_sections() {
  var _phase = (trail_pos div 2) mod 4;

  for (var i = 0; i < array_length(body_inst); i++) {
    if (!instance_exists(body_inst[i]))
      continue;

    with (body_inst[i]) {
      image_index = 1 - (_phase mod 2);

      // The small section is turned all the way around: upright, mirrored, upside down and mirrored, upside down
      if (object_index == obj_boss_moldorm_body_s) {
        image_index = (_phase == 1 || _phase == 2 ? 1 : 0);
        image_yscale = (_phase < 2 ? -1 : 1);
      }
    }
  }
}

/// @function moldorm_check_link_bounce()
/// @desc Throws Link back when he hits the head with his sword or touches it. Touching it also hurts him.
/// @self Id.Instance
function moldorm_check_link_bounce() {
  if (obj_link.state == LINK_STATE.FALLING_OVER_EDGE || obj_link.state == LINK_STATE.FALLING)
    exit;

  if (hit_started && hit_link_weapon_class == LINK_WEAPON_CLASS.SWORD) {
    moldorm_squeeze_head();
    if (alttp_visuals)
      sound_play(SND_THUMP);
    with (obj_link) {
      link_throw();
      link_bounce_back(point_direction(other.x, other.y, x, y), 3, 16, !other.alttp_visuals);
    }
    exit;
  }

  if (stun_frames > 0 || obj_link.bounce_back || obj_link.state == LINK_STATE.HIT)
    exit;
  if (!moldorm_head_touches_link())
    exit;

  moldorm_squeeze_head();
  with (obj_link) {
    var _dir = point_direction(other.x, other.y, x, y);
    link_hit(_dir, 2.5, 24, 2.75);

    // He is thrown back even if he can't be hurt right now
    if (state != LINK_STATE.HIT && LINK_HEALTH > 0) {
      link_throw();
      link_bounce_back(_dir, 2.5, 24, !other.alttp_visuals);
    }
  }
}

/// @function moldorm_step_death()
/// @desc Blows up the sections from the tail on, then the head, and drops the reward.
/// @self Id.Instance
function moldorm_step_death() {
  death_frames++;

  for (var i = MOLDORM_SECTION.TAIL; i >= MOLDORM_SECTION.BODY_L1; i--) {
    var _explode_time = MOLDORM_DEATH_SECTION_TIME + ((MOLDORM_SECTION.TAIL - i) * MOLDORM_DEATH_SECTION_DELAY);
    if (death_frames == _explode_time && instance_exists(body_inst[i])) {
      instance_create_layer(body_inst[i].x, body_inst[i].y, "ObjsHighest", obj_explosion_large,
        { floor_level: floor_level });
      instance_destroy(body_inst[i]);
    }
  }

  var _head_frames = death_frames - MOLDORM_DEATH_HEAD_TIME;
  if (_head_frames >= 0 && _head_frames mod MOLDORM_DEATH_HEAD_DELAY == 0) {
    var _x = x + (irandom_range(-3, 3) * 4);
    var _y = y + (irandom_range(-3, 3) * 4);
    instance_create_layer(_x, _y, "ObjsHighest", obj_explosion_large, { floor_level: floor_level });
  }

  show_head = (death_frames < MOLDORM_DEATH_FLICKER_TIME) ||
    (death_frames < MOLDORM_DEATH_GONE_TIME && death_frames mod 2 == 0);

  if (death_frames == MOLDORM_DEATH_END_TIME) {
    curse_check_task(CURSE_TASKS.KILL);
    global.stats_to_add[STAT.MONSTERS]++;
    instance_create_layer(x, y, "System", obj_boss_heart_crystal);
    instance_destroy(id);
  }
}

/// @function moldorm_draw_head_alttp()
/// @desc Draws the head and its eyes with the drawn angles of A Link to the Past instead of rotating them.
/// @self Id.Instance
function moldorm_draw_head_alttp() {
  var _phase = (trail_pos div 2) mod 2;

  // The squeezed image is one pixel higher than the normal ones
  if (squeeze_frames mod 4 >= 2)
    draw_sprite_ext(spr_boss_moldorm_head_hit, 1, x, y + 1, (_phase == 0 ? -1 : 1), 1, 0, c_white, 1);
  else
    draw_sprite(spr_boss_moldorm_head, 1 - _phase, x, y);

  var _roll = (state == ENEMY_STATE.WALKING || state == ENEMY_STATE.SLEEP ? 0 : frame);
  for (var i = -1; i <= 1; i += 2) {
    var _eye_angle = (angle + i + 16) mod 16;
    var _look_angle = (_eye_angle + _roll) mod 16;

    // The sprite has 8 angles, counterclockwise from the right
    draw_sprite(spr_boss_moldorm_eye, (8 - (_look_angle div 2)) mod 8, x + global.moldorm_eye_x[_eye_angle],
      y + global.moldorm_eye_y[_eye_angle]);
  }
}

/// @function mini_moldorm_init_alttp()
/// @desc Prepares a Mini Moldorm to move and look like in A Link to the Past.
/// @self Id.Instance
function mini_moldorm_init_alttp() {
  angle = (alttp_logic ? 0 : enemy_dir_to_turn_angle(dir));
  move_state = MOLDORM_MOVE.STRAIGHT;
  move_frames = 0; // Frames left in this state
  move_count = 0; // Turns since it last charged
  turn_dir = 1;

  frame = 0;
  trail_pos = 0;
  mini_moldorm_gather_sections();
}

/// @function mini_moldorm_gather_sections()
/// @desc Pulls the body and the tail into the head. They come out again once it moves on.
/// @self Id.Instance
function mini_moldorm_gather_sections() {
  trail_x = array_create(MINI_MOLDORM_TRAIL_SIZE, x);
  trail_y = array_create(MINI_MOLDORM_TRAIL_SIZE, y);
}

/// @function mini_moldorm_record_place()
/// @desc Remembers where the head is, for the sections that follow it.
/// @self Id.Instance
function mini_moldorm_record_place() {
  trail_pos = (trail_pos + 1) mod MINI_MOLDORM_TRAIL_SIZE;
  trail_x[trail_pos] = x;
  trail_y[trail_pos] = y;
}

/// @function mini_moldorm_step_alttp()
/// @desc Moves a Mini Moldorm like in A Link to the Past. The parent's Step event has already moved the head.
/// @self Id.Instance
function mini_moldorm_step_alttp() {
  frame++;
  move_frames = max(move_frames - 1, 0);

  if (wall_collide_x || wall_collide_y) {
    angle = (angle + 8) mod 16;
    turn_dir = choose(turn_dir, -turn_dir);
  }
  moldorm_step_move(MINI_MOLDORM_CHARGE_TURN);

  vx = global.moldorm_speeds[0][angle] / ENEMY_SUBPIXELS;
  vy = global.moldorm_speeds[0][(angle + 12) mod 16] / ENEMY_SUBPIXELS;
}

/// @function mini_moldorm_draw_alttp()
/// @desc Draws a Mini Moldorm with its sections where the head has been, and its eyes at the 16 angles of
/// A Link to the Past.
/// @self Id.Instance
function mini_moldorm_draw_alttp() {
  var _tail_place = (trail_pos - MINI_MOLDORM_TAIL_DELAY + MINI_MOLDORM_TRAIL_SIZE) mod MINI_MOLDORM_TRAIL_SIZE;
  var _body_place = (trail_pos - MINI_MOLDORM_BODY_DELAY + MINI_MOLDORM_TRAIL_SIZE) mod MINI_MOLDORM_TRAIL_SIZE;
  draw_sprite(spr_enemy_moldorm_tail, 0, trail_x[_tail_place], trail_y[_tail_place]);
  draw_sprite(spr_enemy_moldorm_body_spikes, 0, trail_x[_body_place], trail_y[_body_place]);
  draw_sprite(spr_enemy_moldorm_head_spikes, 0, x, y);

  for (var i = -1; i <= 1; i += 2) {
    var _eye_angle = (angle + i + 16) mod 16;
    draw_sprite(spr_enemy_moldorm_eye, 0, x + global.mini_moldorm_eye_x[_eye_angle],
      y + global.mini_moldorm_eye_y[_eye_angle]);
  }
}
