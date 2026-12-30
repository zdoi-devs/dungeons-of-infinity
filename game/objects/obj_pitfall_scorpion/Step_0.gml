/// @description obj_pitfall_scorpion Step Event

x += vx;

if (x < camera_get_view_x(view_camera[arcade_screen_view]) - 32)
  instance_destroy(self);

if (x < obj_arcade_pitfall.harry.x - 10 && !added_points) {
  obj_arcade_pitfall.score_points += 50;
  added_points = true;
}
