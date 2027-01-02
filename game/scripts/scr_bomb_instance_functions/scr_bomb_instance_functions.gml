// Feather disable GM2064

/// @function bomb_check_link_damage(_floor_level, [_radius], [_max_damage])
/// @desc Hurts Link if he is within the blast. The damage falls off with distance, and the Pendant of
/// Protection blocks it.
/// @self Id.Instance
/// @param {Real} _floor_level Floor the check happens on (LOWER, UPPER or UPPER_LOWER)
/// @param {Real} [_radius] Radius of the blast in pixels
/// @param {Real} [_max_damage] Damage at the center of the blast
function bomb_check_link_damage(_floor_level, _radius = 24, _max_damage = 2) {
  if (pendant_check(PENDANT.PROTECTION))
    exit;

  var _link_inst;
  if (global.alttp_hitbox && object_index == obj_bomb_explosion)
    _link_inst = (collision_check_floor_level(_floor_level, obj_link.id) && bomb_blast_reaches_link() ? obj_link.id : noone);
  else
    _link_inst = obj_collision_circle(x, y, _radius, obj_link, _floor_level);

  if (_link_inst == noone)
    exit;

  var _dist_to_link = point_distance(x, y, obj_link.x, obj_link.y - 6);
  var _damage_factor = floor(_dist_to_link / 3) * 0.25;
  var _damage = clamp(_max_damage + 1 - _damage_factor, 0.5, _max_damage);
  if (_damage > 0) {
    with (_link_inst) {
      link_hit(point_direction(other.x, other.y, x, y - 6), 0.5 + _damage, 8 + floor(_damage * 3), _damage);
    }
  }
}

/// @function bomb_blast_reaches_link()
/// @desc Checks whether Link is within the square that a bomb of A Link to the Past reaches.
/// @self Id.Instance
/// @return {Bool} True if he is
function bomb_blast_reaches_link() {
  // From the explosion to the middle of Link's 16x24 pixels
  return abs(floor(obj_link.x) - floor(x)) < ALTTP_BLAST_SIZE + 8 &&
    abs(floor(obj_link.y) - 9 - floor(y)) < ALTTP_BLAST_SIZE + 12;
}

/// @function bomb_check_link_blast(_floor_level, _max_damage)
/// @desc Hurts Link if he is within the blast, and blows him away like A Link to the Past does. The distance
/// changes how far he flies, but not the damage. The Pendant of Protection blocks it.
/// @self Id.Instance
/// @param {Real} _floor_level Floor the check happens on (LOWER, UPPER or UPPER_LOWER)
/// @param {Real} _max_damage Damage that the bomb does at most without the option
function bomb_check_link_blast(_floor_level, _max_damage) {
  if (pendant_check(PENDANT.PROTECTION) || !collision_check_floor_level(_floor_level, obj_link.id))
    exit;

  // From the explosion to the middle of Link's 16x24 pixels
  var _distance_x = floor(obj_link.x) - floor(x);
  var _distance_y = floor(obj_link.y) - 9 - floor(y);
  if (!bomb_blast_reaches_link())
    exit;

  var _distance = abs(_distance_x) + abs(_distance_y);
  var _blast = global.alttp_blasts[_distance div ALTTP_BLAST_DISTANCE_STEP];

  // The original aims from the explosion to a point near Link's feet, 8 pixels below his middle
  var _velocity = enemy_steer(_distance_x, _distance_y + 8, _blast.speed);

  with (obj_link)
    link_blast(_velocity.vx / ENEMY_SUBPIXELS, _velocity.vy / ENEMY_SUBPIXELS, _blast, _max_damage / 2);
}
