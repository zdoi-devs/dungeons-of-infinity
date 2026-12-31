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

  var _link_inst = obj_collision_circle(x, y, _radius, obj_link, _floor_level);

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
