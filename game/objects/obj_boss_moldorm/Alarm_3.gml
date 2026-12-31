/// @description obj_boss_moldorm Alarm 3 Event - Start walking after hit timer

state = ENEMY_STATE.WALKING;

dir_v = sign(angle_difference(point_direction(x, y, obj_link.x, obj_link.y), dir));
eye_a = dir;
hunt_link = true;
alarm[1] = -1;
alarm[6] = 90;

if (energy <= low_energy) {
  speed_index = 1;
}
