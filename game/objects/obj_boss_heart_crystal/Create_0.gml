/// @description obj_boss_heart_crystal Create Event - Drops the heart container and crystal after a boss fight

spawned_heart = false;
spawn_crystal = false;
crystal_delay = 70;

if (item_allowed(ITEM_CLASS.HEART_PIECE, 0, ITEM_FROM.ENEMY)) {
  alarm[0] = 10;
} else {
  alarm[1] = crystal_delay;
}
