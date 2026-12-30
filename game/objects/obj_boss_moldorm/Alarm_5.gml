/// @description obj_boss_moldorm Alarm 5 Event - Explosion

// Feather disable GM2064

for (var _body_index = MOLDORM_SECTION.TAIL; _body_index >= MOLDORM_SECTION.BODY_L1; _body_index--) {
  if (instance_exists(body_inst[_body_index])) {
    instance_create_layer(body_inst[_body_index].x, body_inst[_body_index].y, "ObjsHighest", obj_explosion_large, { floor_level: floor_level });
    instance_destroy(body_inst[_body_index]);
    alarm[5] = _body_index == MOLDORM_SECTION.BODY_L1 ? 60 : 20;
    exit;
  }
}

if (final_explosions > 0) {
  instance_create_layer(x + irandom_range(-12, 12), y + irandom_range(-12, 12), "ObjsHighest", obj_explosion_large, { floor_level: floor_level });
  if (final_explosions <= 2)
    show_head = false;
  final_explosions--;
  if (final_explosions == 0) {
    alarm[7] = 20;
    curse_check_task(CURSE_TASKS.KILL);
    global.stats_to_add[STAT.MONSTERS]++;
  } else {
    alarm[5] = 10;
  }
}
