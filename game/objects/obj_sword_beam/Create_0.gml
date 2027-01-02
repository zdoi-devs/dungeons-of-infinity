/// @description obj_sword_beam Create Event - Beam shot by the sword at full health

// Feather disable GM2064
event_inherited();

x = obj_link.x;
obj_set_y(obj_link.y - 6);

floor_level = obj_link.floor_level;
floor_level_str = get_floor_level_string(floor_level);

outside_camera_destroy = true;

travel_speed = 4.5;

switch (obj_link.facing) {
  case DIR_UP:
    vy = -travel_speed;
    break;

  case DIR_DOWN:
    vy = travel_speed;
    break;

  case DIR_LEFT:
    vx = -travel_speed;
    break;

  case DIR_RIGHT:
    vx = travel_speed;
    break;
}

allow_collision = false; // Prevent collision for a few frames to get away from Link, otherwise the beam collides first before the sword.
alarm[0] = 4;

beam_effect_inst = instance_create_layer(x, y, layer, obj_sword_beam_effect, { room_index: room_index, travel_speed: travel_speed, floor_level: floor_level });
