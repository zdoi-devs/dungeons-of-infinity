/// @function stop_star()
/// @desc Ends the invincibility of the star.
/// @self Id.Instance
function stop_star() {
  invincible = false;
  star_active = false;
  if (state != LINK_STATE.STAR)
    exit;
  alarm[7] = -1;
  alarm[8] = -1;
  instance_destroy(obj_sword);
}
