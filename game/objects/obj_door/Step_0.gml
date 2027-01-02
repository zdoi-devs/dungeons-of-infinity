/// @description obj_door Step Event

if (open) {
  if (Status != DOOR_STATUS.CLOSED_HALF)
    update_status = true;
  Status = DOOR_STATUS.CLOSED_HALF;

  door_change_ani_frame++;
  if (door_change_ani_frame >= 8) {
    open = false;

    // Like in A Link to the Past, the door is heard once it is fully open, after the sound of what opened it
    if (!sound_is_playing(SND_DOOR_OPEN))
      sound_play(SND_DOOR_OPEN);

    Status = exits_level ? DOOR_STATUS.EXIT : DOOR_STATUS.OPEN;

    door_change_ani_frame = 0;

    update_status = true;
  }
}

if (close) {
  if ((Status == DOOR_STATUS.OPEN || Status == DOOR_STATUS.ENTRANCE) && !sound_is_playing(SND_DOOR_CLOSE))
    sound_play(SND_DOOR_CLOSE);

  if (Status != DOOR_STATUS.CLOSED_HALF)
    update_status = true;
  Status = DOOR_STATUS.CLOSED_HALF;

  door_change_ani_frame++;
  if (door_change_ani_frame >= 8) {
    close = false;
    Status = DOOR_STATUS.CLOSED;
    door_change_ani_frame = 0;

    update_status = true;

    if (!(global.level.Index == DUNGEON_LEVEL.AGHANIM2 && template_check(room_index, ROOM_TEMPLATE_CLASS.OTHER, ROOM_TEMPLATE_CLASS_OTHER.UNIQUE, "FinalBoss"))) {
      with (obj_link) {
        link_end_room_transition();
      }
    } else {
      // The final boss starts with a scene, so a dash ends here
      with (obj_link) {
        if (dash_resume) {
          dash_resume = false;
          link_update_state(LINK_STATE.IDLE);
        }
      }
    }

    global.paused = false;
  }
}

if (unlock) {
  if (Status != DOOR_STATUS.LOCKED_HALF)
    update_status = true;
  Status = DOOR_STATUS.LOCKED_HALF;

  door_change_ani_frame++;
  if (door_change_ani_frame >= 8) {
    unlock = false;
    Status = DOOR_STATUS.OPEN;
    door_change_ani_frame = 0;

    update_status = true;
  }
}

if (update_status) {
  door_draw_tiles(self);

  if (wall_inst != noone) {
    if (Status == DOOR_STATUS.OPEN || Status == DOOR_STATUS.EXIT || Status == DOOR_STATUS.SECRET_OPEN) {
      wall_inst.block_link = false;
      wall_inst.block_link_carry = (Status == DOOR_STATUS.EXIT);
      wall_inst.block_projectiles = false;
    }
    if (Status == DOOR_STATUS.CLOSED || Status == DOOR_STATUS.LOCKED || Status == DOOR_STATUS.SECRET_CLOSED || Status == DOOR_STATUS.CURTAIN) {
      wall_inst.block_link = true;
      wall_inst.block_link_carry = true;
      wall_inst.block_projectiles = true;
    }

    with (obj_link) {
      if (house_inside)
        other.wall_inst.block_link_carry = true;
    }
  }

  door_update_lights();

  update_status = false;
}
