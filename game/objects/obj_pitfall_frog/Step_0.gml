/// @description obj_pitfall_frog Step Event

event_inherited();

if (jumping) {
  vy += 0.14;

  if (y >= max_y) {
    y = max_y;
    vx = 0;
    vy = 0;
    alarm[1] = 25;
    image_index = 0;
    jumping = false;
  }
}
