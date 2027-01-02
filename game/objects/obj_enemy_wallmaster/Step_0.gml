/// @description obj_enemy_wallmaster Step Event

// Feather disable GM2064
event_inherited();

if (spawn_wait)
  exit;

if (pre_destroyed) {
  instance_create_layer(start_x, start_y, "Objs_Upper", obj_enemy_wallmaster, { floor_level: UPPER_LOWER,
    item_holding: -1,
    section_id: 0,
    room_index: start_room_index,
    dir_init: dir_init });
  exit;
}

if (template_check(global.transition_room_index, ROOM_TEMPLATE_CLASS.OTHER, ROOM_TEMPLATE_CLASS_OTHER.BOSS)) {
  instance_destroy(id);
  exit;
}

if (template_check(obj_link.room_index, ROOM_TEMPLATE_CLASS.SPECIAL, ROOM_TEMPLATE_CLASS_SPECIAL.FAIRY) ||
  template_check(obj_link.room_index, ROOM_TEMPLATE_CLASS.SPECIAL, ROOM_TEMPLATE_CLASS_SPECIAL.GEM_POND)) {
  enemy_update_state(ENEMY_STATE.IDLE);
  exit;
}

if (knock_back_done || stun_done) {
  enemy_update_state(ENEMY_STATE.IDLE);
}

PAUSE_CHECK;

// If passing through these room types, make him invisible, check all 4 corners
var _room_index_tl = dungeon_get_room_index(bbox_left, bbox_top);
var _room_index_tr = dungeon_get_room_index(bbox_right, bbox_top);
var _room_index_bl = dungeon_get_room_index(bbox_left, bbox_bottom);
var _room_index_br = dungeon_get_room_index(bbox_right, bbox_bottom);

var _invisible1 = template_check(_room_index_tl, ROOM_TEMPLATE_CLASS.SPECIAL, ROOM_TEMPLATE_CLASS_SPECIAL.FAIRY) ||
  template_check(_room_index_tl, ROOM_TEMPLATE_CLASS.SPECIAL, ROOM_TEMPLATE_CLASS_SPECIAL.GEM_POND) ||
  template_check(_room_index_tl, ROOM_TEMPLATE_CLASS.OTHER, ROOM_TEMPLATE_CLASS_OTHER.BOSS);
var _invisible2 = template_check(_room_index_tr, ROOM_TEMPLATE_CLASS.SPECIAL, ROOM_TEMPLATE_CLASS_SPECIAL.FAIRY) ||
  template_check(_room_index_tr, ROOM_TEMPLATE_CLASS.SPECIAL, ROOM_TEMPLATE_CLASS_SPECIAL.GEM_POND) ||
  template_check(_room_index_tr, ROOM_TEMPLATE_CLASS.OTHER, ROOM_TEMPLATE_CLASS_OTHER.BOSS);
var _invisible3 = template_check(_room_index_bl, ROOM_TEMPLATE_CLASS.SPECIAL, ROOM_TEMPLATE_CLASS_SPECIAL.FAIRY) ||
  template_check(_room_index_bl, ROOM_TEMPLATE_CLASS.SPECIAL, ROOM_TEMPLATE_CLASS_SPECIAL.GEM_POND) ||
  template_check(_room_index_bl, ROOM_TEMPLATE_CLASS.OTHER, ROOM_TEMPLATE_CLASS_OTHER.BOSS);
var _invisible4 = template_check(_room_index_br, ROOM_TEMPLATE_CLASS.SPECIAL, ROOM_TEMPLATE_CLASS_SPECIAL.FAIRY) ||
  template_check(_room_index_br, ROOM_TEMPLATE_CLASS.SPECIAL, ROOM_TEMPLATE_CLASS_SPECIAL.GEM_POND) ||
  template_check(_room_index_br, ROOM_TEMPLATE_CLASS.OTHER, ROOM_TEMPLATE_CLASS_OTHER.BOSS);

invisible = (_invisible1 && _invisible2 && _invisible3 && _invisible4);

switch (state) {
  case ENEMY_STATE.WALKING:

    if (alpha < 1)
      break;

    var _dir = point_direction(x, y, obj_link.x, obj_link.y - 6);
    vx = lengthdir_x(travel_speed + random_range(-speed_mod, speed_mod), _dir);
    vy = lengthdir_y(travel_speed + random_range(-speed_mod, speed_mod), _dir);

    dir = (vx < 0 ? 1 : -1);

    image_index = (z_frame >= 180 && z_frame <= 270 ? 1 : 0);

    if (distance_to_object(obj_link) < attack_dist && !invisible) {
      if (obj_link.in_door_full) {
        enemy_update_state(ENEMY_STATE.IDLE);
        break;
      } else {
        enemy_update_state(ENEMY_STATE.SHOOTING);
      }
    }

    break;
}

z = z_base + (dsin(z_frame) * 2);
z_frame = (z_frame + 4) mod 360;

if (alpha < 1) {
  alpha += 0.025;
  if (alpha >= 1) {
    alpha = 1;
  }
}

can_hurt_link = (alpha == 1 && !invisible);
