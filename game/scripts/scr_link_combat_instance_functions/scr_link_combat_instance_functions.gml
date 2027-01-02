// Feather disable GM2064

/// @function link_bounce_back(_bounce_dir, _speed, _time, [_sound])
/// @desc Bounces Link away from a wall after a dash.
/// @self Id.Instance
/// @param {Real} _bounce_dir Direction to bounce in
/// @param {Real} _speed Speed in pixels per frame
/// @param {Real} _time Number of frames
/// @param {Bool} [_sound] True to play the bounce sound
function link_bounce_back(_bounce_dir, _speed, _time, _sound = true) {
  bounce_back = true;

  alarm[2] = _time;

  if (_sound)
    sound_restart(SND_BOUNCE);

  with (obj_wall) {
    if (is_stairs) {
      // If link is standing on a stair wall, exit and don't bounce back
      if (place_meeting(x, y, obj_link)) {
        exit;
      }
      block_link = true;
    }
  }

  if (in_door_passage == 0) { // Only send Link bouncing if not in a door passage, otherwise it may crash
    vx = lengthdir_x(_speed, _bounce_dir);
    vy = lengthdir_y(_speed, _bounce_dir);
  }
}

/// @function link_unblock_stairs()
/// @desc Lets Link use the stairs again after link_bounce_back blocked them.
function link_unblock_stairs() {
  with (obj_wall) {
    if (is_stairs)
      block_link = false;
  }
}

/// @function link_update_hit_box(_x, _y)
/// @desc Moves the area in which enemies hurt Link, and gives it the size that the "ALttP Hitbox" option asks for.
/// @self Id.Instance
/// @param {Real} _x X position of Link
/// @param {Real} _y Y position of Link
function link_update_hit_box(_x, _y) {
  hit_box.x = _x;
  hit_box.y = _y;
  hit_box.floor_level = floor_level;
  hit_box.mask_index = global.alttp_hitbox ? spr_link_hit_box_alttp : spr_link_hit_box;
}

/// @function link_get_touched_enemy()
/// @desc Returns an enemy that touches Link's hit box. With the "ALttP Hitbox" option, enemies have the areas of
/// A Link to the Past instead of their collision masks, and only those that can hurt Link right now are returned.
/// @self Id.Instance
/// @return {Id.Instance} The enemy, or noone
function link_get_touched_enemy() {
  var _inst = noone;

  if (!global.alttp_hitbox) {
    with (hit_box)
      _inst = instance_place(x, y, obj_enemy);
    return _inst;
  }

  with (obj_enemy) {
    if (enemy_touches_link(other.hit_box.x, other.hit_box.y)) {
      with (other) {
        if (enemy_can_hurt_link(other.id))
          _inst = other.id;
      }
      if (_inst != noone)
        break;
    }
  }

  return _inst;
}

/// @function link_get_touched_soldier_weapon()
/// @desc Returns a soldier's weapon that touches Link's hit box.
/// @self Id.Instance
/// @return {Id.Instance} The weapon, or noone
function link_get_touched_soldier_weapon() {
  if (!global.alttp_hitbox) {
    with (hit_box)
      return instance_place(x, y, obj_soldier_weapon);
  }

  var _link_box = link_get_hit_box(hit_box.x, hit_box.y);
  with (obj_soldier_weapon) {
    if (floor_level == other.floor_level && hit_boxes_touch(soldier_weapon_get_hit_box(), _link_box))
      return id;
  }

  return noone;
}

/// @function link_get_touched_projectile()
/// @desc Returns a projectile that touches Link. With the "ALttP Hitbox" option, only those that can hurt him are
/// returned, and those that his shield stops before they reach him.
/// @self Id.Instance
/// @return {Id.Instance} The projectile, or noone
function link_get_touched_projectile() {
  if (!global.alttp_hitbox)
    return instance_place(x, y, obj_projectile);

  var _link_box = link_get_hit_box(x, y);
  with (obj_projectile) {
    if (!enemy || floor_level != other.floor_level)
      continue;

    var _box = projectile_get_hit_box(x, y) ?? [bbox_left, bbox_top, bbox_right, bbox_bottom];
    if (hit_boxes_touch(_box, _link_box))
      return id;

    if (object_index == obj_red_ball) {
      var _is_blocked = false;
      with (other)
        _is_blocked = shield_hit(other.id, other.x, other.y);
      if (_is_blocked)
        return id;
    }
  }

  return noone;
}

/// @function link_get_hurt_inst()
/// @desc Returns what attacks with a collision check of their own have to touch to hurt Link. A Link to the Past
/// uses the same small area for all of them, while this game uses all of Link without the option.
/// @return {Id.Instance} Link or his hit box
function link_get_hurt_inst() {
  if (!global.alttp_hitbox)
    return obj_link.id;

  with (obj_link)
    link_update_hit_box(x, y);

  return obj_link.hit_box;
}

/// @function link_check_enemies()
/// @desc Checks whether Link is touching an enemy and applies its attack.
/// @self Id.Instance
function link_check_enemies() {
  link_update_hit_box(x + vx, y + vy);

  if (cape)
    exit;

  var _inst = link_get_touched_enemy();
  if (_inst != noone) {
    if (enemy_can_hurt_link(_inst)) {
      switch (_inst.object_index) {
        case obj_enemy_rolling_spike:
          link_hit(point_direction(_inst.x, _inst.y, _inst.x + _inst.vx, _inst.y + _inst.vy), 1.75, 12, _inst.attack);
          break;

        case obj_enemy_bubble:
          link_hit(point_direction(_inst.x, _inst.y, x, y), 1.25, 12, _inst.attack, MAGIC_AMOUNT_BASE_UNIT * 2);
          break;

        case obj_enemy_moving_spike_block:
          link_hit(point_direction(_inst.x, _inst.y, x, y), 2, 12, _inst.attack);
          break;

        case obj_boss_aghanim:
          link_hit(point_direction(_inst.x, _inst.y, x, y), 3.5, 12, _inst.attack);
          break;

        case obj_enemy_guru:
          link_hit(point_direction(_inst.x, _inst.y, x, y), 1.5, 12, _inst.attack, MAGIC_AMOUNT_BASE_UNIT * _inst.Type * 2);
          break;

        default:

          if (_inst.object_index == obj_enemy_bari && _inst.can_shock) { // Special case for Bari, shock Link if he touches them while electric
            link_shock(_inst);
          } else {
            link_hit(point_direction(_inst.x, _inst.y, x, y), 1.25, 12, _inst.attack);
          }
          break;
      }
      exit;
    }
  }

  _inst = link_get_touched_soldier_weapon();
  var _dir;
  if (_inst != noone) {
    if (_inst.floor_level == floor_level && (_inst.can_hurt_link_when_soldier_hurt || enemy_can_hurt_link(_inst.soldier_inst))) {
      switch (_inst.object_index) {
        default:
          _dir = point_direction(_inst.x, _inst.y, x, y);
          break;
        case obj_soldier_weapon_mace:
          _dir = angle_check(_inst.spin_angle + 90);
          break;
      }
      link_hit(_dir, 1.25, 12, _inst.soldier_inst.attack);
      exit;
    }
  }

  _inst = link_get_touched_projectile();
  if (_inst != noone) {
    if (_inst.enemy && _inst.floor_level == floor_level) {
      var _shield_hit = shield_hit(_inst, _inst.x, _inst.y);

      if (_shield_hit) {
        switch (_inst.object_index) {
          default:
            instance_create_layer(_inst.x, _inst.y, "ObjsHigher_" + get_floor_level_string(floor_level), obj_wall_hit, { play_sound: false });
            sound_play(SND_SHIELD);
            break;
          case obj_bone:
            break;
        }
      } else {
        link_hit(point_direction(_inst.x, _inst.y, x, y), _inst.hit_v, _inst.hit_time, _inst.damage);
        if (_inst.object_index == obj_enemy_fireball)
          sound_play(SND_LAMP);
      }

      with (_inst) {
        if (link_touch_destroy) {
          switch (object_index) {
            default:
              instance_destroy(id);
              break;
            case obj_bone:
              destroyed = true;
              break;
          }
        }
      }
    }
  }
}

/// @function enemy_can_hurt_link(_inst)
/// @desc Checks whether touching an enemy hurts Link right now.
/// @self Id.Instance
/// @param {Id.Instance} _inst Enemy to check
/// @return {Bool} True if it does
function enemy_can_hurt_link(_inst) {
  return !global.paused && _inst.can_hurt_link && (_inst.floor_level == floor_level || _inst.floor_level == UPPER_LOWER) && _inst.state != ENEMY_STATE.KNOCK_BACK && _inst.state != ENEMY_STATE.PUSH_BACK && _inst.state != ENEMY_STATE.IDLE && _inst.state != ENEMY_STATE.WAKE && _inst.state != ENEMY_STATE.SLEEP && _inst.state != ENEMY_STATE.STUNNED && _inst.state != ENEMY_STATE.FROZEN && _inst.state != ENEMY_STATE.ON_FIRE && _inst.state != ENEMY_STATE.STONE;
}

/// @function link_hit(_dir, _speed, _time, _max_attack_points, [_magic])
/// @desc Hurts Link and knocks him back, unless he is in a state that protects him.
/// @self Id.Instance
/// @param {Real} _dir Angle to knock him back at
/// @param {Real} _speed Speed in pixels per frame
/// @param {Real} _time Number of frames
/// @param {Real} _max_attack_points Attack points before Link's defense is subtracted
/// @param {Real} [_magic] Magic to take away
function link_hit(_dir, _speed, _time, _max_attack_points, _magic = 0) {
  if (state == LINK_STATE.HIT || state == LINK_STATE.DASH_BONK || state == LINK_STATE.DESCENDING || state == LINK_STATE.AUTO_MOVE || state == LINK_STATE.FALLING_OVER_EDGE || state == LINK_STATE.FALLING || invincible || (cape && state != LINK_STATE.SHOCKED))
    exit;

  if (hookshot_is_pulling())
    exit;

  var _damage = enemy_attack(_max_attack_points);
  health_add(-_damage);

  if (LINK_HEALTH <= 0)
    exit;

  if (_magic > 0 && global.inventory.ItemData[ITEM_CLASS.MAGIC].Amount > 0) {
    magic_use(_magic);
    sound_play(SND_MAGIC_METER);
  }

  link_throw();
  link_update_state(LINK_STATE.HIT);

  link_bounce_back(_dir, _speed, _time, false);
}

/// @function link_blast(_vx, _vy, _blast, _max_attack_points)
/// @desc Hurts Link and blows him through the air like a bomb of A Link to the Past, unless he is in a state that
/// protects him.
/// @self Id.Instance
/// @param {Real} _vx Horizontal speed in pixels per frame
/// @param {Real} _vy Vertical speed in pixels per frame
/// @param {Struct} _blast Entry of global.alttp_blasts
/// @param {Real} _max_attack_points Attack points before Link's defense is subtracted
function link_blast(_vx, _vy, _blast, _max_attack_points) {
  if (state == LINK_STATE.HIT)
    exit;

  link_hit(point_direction(0, 0, _vx, _vy), point_distance(0, 0, _vx, _vy), _blast.frames, _max_attack_points);
  if (state != LINK_STATE.HIT)
    exit; // He was protected, or this killed him

  blast_frames = _blast.frames + 1; // The last one is for landing
  blast_z = -1;
  blast_z_speed = _blast.z_speed;
  blast_z_speed_start = _blast.z_speed;
  blast_bounces = 0;
}

/// @function link_step_blast()
/// @desc Moves Link up and down while a bomb blows him away. He flies over holes, but falls into them where he
/// touches the floor.
/// @self Id.Instance
/// @return {Bool} True if he falls into a hole
function link_step_blast() {
  // Like the original, this compares whole pixels. Below 0 is on the floor
  if (blast_z_speed < 0 && floor(blast_z) < 0) {
    blast_z += -1 - floor(blast_z);
    blast_z_speed = -1 / 16;
  } else if (blast_z_speed >= 0 || floor(blast_z) > 0) {
    blast_z_speed -= ALTTP_BLAST_GRAVITY;
  }

  if (blast_z_speed < 0 && floor(blast_z) < 0 && blast_bounces < ALTTP_BLAST_BOUNCES) {
    blast_bounces++;
    blast_z_speed = blast_z_speed_start * (blast_bounces == 1 ? 0.25 : 0.5); // The first bounce is the lowest one
  }

  alarm[2] = 2; // Ends the blast, but not before he landed
  blast_frames = max(1, blast_frames - 1);
  if (blast_frames == 1 && floor(blast_z) < 2 && blast_z_speed < 0) {
    blast_frames = 0;
    vx = 0;
    vy = 0;
    alarm[2] = 1;
    return false;
  }

  blast_z += blast_z_speed;

  if (floor(blast_z) >= 1 || global.level.Index == DUNGEON_LEVEL.START || !link_check_holes(false))
    return false;

  link_unblock_stairs(); // Falling stops the alarm that does this
  return true;
}

/// @function link_enable_flashing()
/// @desc Makes Link invincible and flashing for a moment.
/// @self Id.Instance
function link_enable_flashing() {
  invincible = true;
  hit_flashing_status = true;
  alarm[4] = hit_flashing_length; // Stay invincible/flashing for this long
  alarm[5] = hit_flashing_delay; // Flashing alarm
}

/// @function link_check_spikes()
/// @desc Checks whether Link is touching spikes.
/// @self Id.Instance
function link_check_spikes() {
  if (invincible || cape)
    exit;

  var _spike_block_inst = instance_place(x + vx, y + vy, obj_spike_block);
  if (_spike_block_inst != noone) {
    link_hit(point_direction(_spike_block_inst.x + 8, _spike_block_inst.y + 8, x, y), carrying_speed, 12, _spike_block_inst.damage);
    exit;
  }

  if (pendant_check(PENDANT.PROTECTION))
    exit;

  if (on_spike_tile(get_floor_level_tmid("Tiles_Floor", x, y), x, y)) {
    link_hit(0, 0, 1, 1.5);
  }
}
