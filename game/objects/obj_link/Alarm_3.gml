/// @description obj_link Alarm 3 Event - Curse Health Drain

if (curse_check(CURSE_EFFECTS.HEALTH_DRAIN)) {
  if (LINK_HEALTH > 2) {
    health_add(-0.25);
    if (LINK_HEALTH < 2)
      LINK_HEALTH = 2;
  }
  alarm[3] = global.curse_health_drain_delay;
}
