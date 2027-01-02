/// @description obj_enemy_beamos Step Event

event_inherited();

eye_x = beamos_eye_x();
eye_y = beamos_eye_y();

if (hit_started && state == ENEMY_STATE.KNOCK_BACK) {
  instance_destroy(wall_inst);
  exit;
}

PAUSE_CHECK;

// in spawn_enemies(), it checks for walls to place enemies, so the wall can't be created in the create event since it will detect that wall and never find a good spot
// Any enemies that need walls should do it this way
if (wall_init) {
  wall_inst = wall_obj_create("ObjsHigher_" + floor_level_str, x - 8, y - 16, 2, 2);
  wall_inst.is_enemy = true;
  wall_init = false;
}

if (can_shoot && obj_camera.in_view(eye_x, eye_y) && !obj_link.cape) {
  // Check for wall in between Link
  closest_wall = sight_distance;
  for (var i = 1; i < sight_distance / 4; i++) {
    closest_wall_pos_x = eye_x + lengthdir_x(i * 4, eye_a);
    closest_wall_pos_y = eye_y + lengthdir_y(i * 4, eye_a);
    var _wall_inst = collision_point(closest_wall_pos_x, closest_wall_pos_y, obj_wall, false, true);
    if (_wall_inst != noone) {
      if (_wall_inst != wall_inst && (_wall_inst.block_projectiles || _wall_inst.is_door_entrance)) {
        closest_wall = point_distance(eye_x, eye_y, closest_wall_pos_x, closest_wall_pos_y);
        break;
      }
    }
  }

  var _dist_to_link = point_distance(eye_x, eye_y, obj_link.x, obj_link.y - 6);
  angle_to_link = point_direction(eye_x, eye_y, obj_link.x, obj_link.y - 6);

  if (_dist_to_link <= sight_distance && _dist_to_link < closest_wall && abs(angle_difference(eye_a, angle_to_link)) <= 4) {
    flashing = true;
    eye_move = false;
    can_shoot = false;
    sound_play(SND_MEDUSA);
    alarm[2] = flash_speed;
  }
}

var _new_point_x, _new_point_y;
if (shooting) {
  repeat (BEAMOS_LASER_POINTS_PER_FRAME) {
    _new_point_x = laser_points_x[laser_points - 1] + lengthdir_x(laser_point_spacing, angle_to_link);
    _new_point_y = laser_points_y[laser_points - 1] + lengthdir_y(laser_point_spacing, angle_to_link);
    array_push(laser_points_x, _new_point_x);
    array_push(laser_points_y, _new_point_y);
    array_push(laser_lights, lighting_create_light(room_index, _new_point_x, _new_point_y, 0.09, [0.9, 0.2, 0.2]));

    laser_points++;
  }

  for (var i = 0; i < beamos_laser_min_point(); i++) {
    lighting_update_light_visible(room_index, laser_lights[i], false);
  }

  // With "ALttP Hitbox", Link's area is smaller than the distance that the laser moves in a frame, so check every
  // new point. They go from back to front, because the shield needs the side on which the laser reaches him
  for (var i = laser_points - (global.alttp_hitbox ? BEAMOS_LASER_POINTS_PER_FRAME : 1); i < laser_points; i++) {
    var _point_x = laser_points_x[i];
    var _point_y = laser_points_y[i];
    var _touches_link;
    if (global.alttp_hitbox) {
      var _point_box = [floor(_point_x) - 2, floor(_point_y) - 2, floor(_point_x) + 2, floor(_point_y) + 2];
      _touches_link = hit_boxes_touch(_point_box, link_get_hit_box(obj_link.x, obj_link.y));
    } else {
      _touches_link = (collision_point(_point_x, _point_y, obj_link, false, true) != noone);
    }

    if (_touches_link) {
      with (obj_link) {
        if (!shield_hit(other.id, _point_x, _point_y)) {
          link_hit(other.angle_to_link, 4, 16, other.attack);
        }
      }
      beamos_laser_hit(_point_x, _point_y);
      exit;
    }
  }

  var _wall_inst = collision_point(_new_point_x, _new_point_y, obj_wall, false, true);
  if (_wall_inst != noone) {
    if (_wall_inst != wall_inst && (_wall_inst.block_projectiles || _wall_inst.is_door_entrance)) {
      beamos_laser_hit(_new_point_x, _new_point_y);
      exit;
    }
  }
}
