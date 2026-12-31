/// @description obj_npc_old_lady End Step Event

if (!global.speedrun && !db_started && state == NPC_STATE_OLD_LADY.LETTER && obj_link.state != LINK_STATE.IDLE && !global.paused) {
  global.paused = true;
  with (obj_link) {
    link_update_state(LINK_STATE.IDLE);
    facing = DIR_LEFT;
    link_update_sprites();
  }
}
