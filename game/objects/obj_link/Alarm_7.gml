/// @description obj_link Alarm 7 Event - Star color cycle

if (obj_link.state == LINK_STATE.STAR) {
  star_color_index = (star_color_index + 1) mod array_length(star_colors);
  star_light_index = (star_light_index + 0.5) mod array_length(star_light_colors);

  repeat (4) {
    instance_create_layer(x + irandom_range(-star_sparkle_dist, star_sparkle_dist), y + irandom_range(-star_sparkle_dist, star_sparkle_dist), "Objs_" + get_floor_level_string(floor_level), obj_sparkle);
  }

  alarm[7] = star_color_delay;
}

// Start fading song about 90 frames from ending
if (alarm[8] <= 90) {
  var _room_song_index = global.level.Rooms[global.current_room_index].room_song_index;
  music_fade(0, 90, _room_song_index);
}
