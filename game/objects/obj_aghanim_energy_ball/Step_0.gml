/// @description obj_aghanim_energy_ball Step Event

PAUSE_OBJ;

x += vx;
y += vy;

obj_set_y(y);

switch (obj_boss_aghanim.energy_ball_pal_index) {
  case 0:
    lighting_update_light_rgb(room_index, light_index, ((vx != 0 || vy != 0) ? [1.3, 0.9, 0.5] : [1.0, 0.6, 0.3]));
    break;
  case 1:
    lighting_update_light_rgb(room_index, light_index, ((vx != 0 || vy != 0) ? [0.5, 1.1, 1.6] : [0.4, 0.7, 1.2]));
    break;
}

event_inherited();

if (wall_collided)
  instance_destroy(id);
