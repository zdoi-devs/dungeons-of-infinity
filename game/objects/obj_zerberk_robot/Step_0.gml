/// @description obj_zerberk_robot Step Event

if (destroyed) {
  instance_create_layer(x, y, layer, obj_zerberk_robot_destroyed);
  instance_destroy(self);
  exit;
}

hero_dir = point_direction(x, y, obj_zerberk_hero.x, obj_zerberk_hero.y);

if (!walk || obj_zerberk_hero.dead) {
  sprite_index = spr_zerberk_robot_standing;
  exit;
}

var _face_dir = dir_face_angle(hero_dir);
switch (_face_dir) {
  case DIR_UP:
    sprite_index = spr_zerberk_robot_walking_up;
    break;
  case DIR_DOWN:
    sprite_index = spr_zerberk_robot_walking_down;
    break;
  case DIR_LEFT:
    sprite_index = spr_zerberk_robot_walking_left;
    break;
  case DIR_RIGHT:
    sprite_index = spr_zerberk_robot_walking_right;
    break;
}

vx = lengthdir_x(walk_speed, hero_dir);
vy = lengthdir_y(walk_speed, hero_dir);

var _old_mask = mask_index;
mask_index = spr_zerberk_robot_wall_collision_mask;

x += vx;
if (zerberk_wall_collision_x(id) || zerberk_wall_collision_y(id)) {
  x -= vx;
}

y += vy;
if (zerberk_wall_collision_x(id) || zerberk_wall_collision_y(id)) {
  y -= vy;
}

mask_index = _old_mask;
