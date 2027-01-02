/// @description obj_enemy_bubble Step Event

event_inherited();

lighting_update_light_visible(room_index, light_index, state == ENEMY_STATE.WALKING);

PAUSE_CHECK;

lighting_update_light_pos(room_index, light_index, x, y);

spark_frame = (spark_frame + 1) mod (array_length(global.bubble_spark_x) * BUBBLE_POSE_TIME);

for (var i = 0; i < 4; i++) {
  bubble_angle[i] = (bubble_angle[i] + 4) mod 360;
}
