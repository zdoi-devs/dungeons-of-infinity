/// @description obj_projectile Step Event

if (global.paused)
  exit;

if (outside_destroyed)
  exit;

// Check for walls

if (!wall_collide_delay) {
  var _wall_inst = instance_place(x, y_base, obj_wall);

  if (_wall_inst != noone) {
    var _wall_collide = true;

    switch (_wall_inst.tile_gid) {
      case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_T:
      case TEMPLATE_OBJ_GID.WALL_SIDE_T:
        if (y >= _wall_inst.y + _wall_inst.sprite_height || vy == 0)
          _wall_collide = false;
        break;

      case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_B:
      case TEMPLATE_OBJ_GID.WALL_SIDE_B:
        if (y <= _wall_inst.y || vy == 0)
          _wall_collide = false;
        break;

      case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_L:
      case TEMPLATE_OBJ_GID.WALL_SIDE_L:
        if (x >= _wall_inst.x + _wall_inst.sprite_width || vx == 0)
          _wall_collide = false;
        break;

      case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_R:
      case TEMPLATE_OBJ_GID.WALL_SIDE_R:
        if (x <= _wall_inst.x || vx == 0)
          _wall_collide = false;
        break;

      case TEMPLATE_OBJ_GID.WALL_INNER_TL:
      case TEMPLATE_OBJ_GID.WALL_LOWER_INNER_TL:
        if ((x >= _wall_inst.x + _wall_inst.sprite_width) || (y >= _wall_inst.y + _wall_inst.sprite_height))
          _wall_collide = false;
        break;

      case TEMPLATE_OBJ_GID.WALL_INNER_TR:
      case TEMPLATE_OBJ_GID.WALL_LOWER_INNER_TR:
        if ((x <= _wall_inst.x) || (y >= _wall_inst.y + _wall_inst.sprite_height))
          _wall_collide = false;
        break;

      case TEMPLATE_OBJ_GID.WALL_INNER_BL:
      case TEMPLATE_OBJ_GID.WALL_LOWER_INNER_BL:
        if ((x >= _wall_inst.x + _wall_inst.sprite_width) || (y <= _wall_inst.y))
          _wall_collide = false;
        break;

      case TEMPLATE_OBJ_GID.WALL_INNER_BR:
      case TEMPLATE_OBJ_GID.WALL_LOWER_INNER_BR:
        if (x <= _wall_inst.x || y <= _wall_inst.y)
          _wall_collide = false;
        break;
    }
    if (_wall_collide && (floor_level == _wall_inst.floor_level || _wall_inst.floor_level == UPPER_LOWER) && _wall_inst.block_projectiles) {
      wall_collide_delay = true;
      if ((object_index == obj_pot && vy > 0) || object_index == obj_bone) { // Allow more time to get into wall
        alarm[10] = 5;
      } else if (object_index == obj_arrow) {
        alarm[10] = 1;
      } else {
        alarm[10] = 2;
      }
    }
  }
}

if (outside_room_destroy) {
  if (!point_in_rectangle(x, y, global.current_room.x + 20, global.current_room.y + 20, global.current_room.x + global.current_room.width - 21, global.current_room.y + global.current_room.height - 21)) {
    outside_destroyed = true;
    instance_destroy(id);
  }
}

if (outside_camera_destroy) {
  if (!point_in_rectangle(x, y, obj_camera.X - 16, obj_camera.Y - 16, obj_camera.X2 + 16, obj_camera.Y2 + 16)) {
    outside_destroyed = true;
    instance_destroy(id);
  }
}
