/// @description obj_boss_moldorm Step Event

event_inherited();

sound_paused = obj_pause_sound(sound, sound_paused);

PAUSE_CHECK;

sound_update_pan(sound);

if (obj_link.state != LINK_STATE.FALLING_OVER_EDGE && obj_link.state != LINK_STATE.FALLING && state != ENEMY_STATE.KILLED) {
  if ((hit_started && hit_link_weapon_class == LINK_WEAPON_CLASS.SWORD) || obj_collision(x, y, obj_link, floor_level)) {
    sprite_index = spr_boss_moldorm_head_hit;
    alarm[4] = 30;
    with (obj_link) {
      link_throw();
      link_bounce_back(point_direction(other.x, other.y, x, y), 3, 14);
    }
  }
}

var _previous_points;
if (state != ENEMY_STATE.KILLED) {
  _previous_points = array_length(ppx);
  for (var i = _previous_points - 1; i > 0; i--) {
    ppx[i] = ppx[i - 1];
  }
  _previous_points = array_length(ppy);
  for (var i = _previous_points - 1; i > 0; i--) {
    ppy[i] = ppy[i - 1];
  }

  ppx[0] = x;
  ppy[0] = y;
}

for (var _section_index = 0; _section_index < 4; _section_index++) {
  if (instance_exists(body_inst[_section_index])) {
    body_inst[_section_index].x = ppx[pp[_section_index][speed_index]];
    with (body_inst[_section_index]) {
      obj_set_y(other.ppy[other.pp[_section_index][other.speed_index]]);
    }
  }
}

if (wall_collide_x || wall_collide_y) {
  dir = point_direction(0, 0, vx, vy);
  if (state == ENEMY_STATE.WALKING)
    sound_play(SND_THUMP);
}

switch (state) {
  case ENEMY_STATE.WALKING:
    vx = lengthdir_x(travel_speed[speed_index], dir);
    vy = lengthdir_y(travel_speed[speed_index], dir);

    dir = (dir + (dir_v * 5)) mod 360;

    if (hunt_link) {
      if (collision_line(x, y, x + lengthdir_x(128, dir), y + lengthdir_y(128, dir), obj_link, false, true)) {
        dir_v = 0;
        alarm[1] = irandom_range(40, 60);
        alarm[8] = -1;
        hunt_link = false;
      }
    }

    // Twice as often when it moves faster. When link dies, it kills all the sounds, so if he is revived, we have to replay this sound
    var _skitter = speed_index == 0 ? SND_MOLDORM_SKITTER : SND_MOLDORM_SKITTER_FAST;
    if (sound == noone || sound.sound != _skitter || !sound_is_playing(sound)) {
      sound_finish(sound);
      sound = sound_play(_skitter, true);
    }

    strike_allowed = true;
    with (obj_boss_moldorm_tail) {
      hit_allowed = true;
    }

    break;

  case ENEMY_STATE.HIT:
  case ENEMY_STATE.KILLED:
    knock_back_color_frame = (knock_back_color_frame + 1) mod global.knock_back_color_frames;
  case ENEMY_STATE.IDLE:
    eye_a = (eye_a + 30) mod 360;
    vx = 0;
    vy = 0;
    strike_allowed = false;
    with (obj_boss_moldorm_tail) {
      hit_allowed = false;
    }
    break;
}
