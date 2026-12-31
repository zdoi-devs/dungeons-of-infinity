/// @description obj_intro Step Event

switch (state) {
  case INTRO_STATE.INTRO:
    if (dialogue_active) {
      if (!instance_exists(global.db_inst)) {
        if (dialogue_index < array_length(dialogue)) {
          alarm[4] = 45;
        } else {
          intro_show_link();
        }
      }
    }
    break;

  case INTRO_STATE.FADE:
    dark_screen_alpha -= 0.075;
    if (dark_screen_alpha <= 0) {
      dark_screen_alpha = 0;
      obj_hud.show_level_name = true;
      state = INTRO_STATE.START;
    }
    break;

  case INTRO_STATE.START:
    if (!created_wall && obj_link.state != LINK_STATE.AUTO_MOVE) {
      obj_link.castle_entrance_wall_inst = wall_obj_create("Objs_Upper", obj_camera.X, obj_camera.Y + 212, 32, 4);
      created_wall = true;
    }

    // Check to see if you ran out of bombs
    if (!obj_castle_wall_door.opened) {
      if (!no_more_bombs && instance_number(obj_bush) == 0 && instance_number(obj_bush_destroy) == 0 && instance_number(obj_item_bombs) == 0 && instance_number(obj_bomb) == 0 && instance_number(obj_bomb_explosion) == 0 && global.inventory.ItemData[ITEM_CLASS.BOMBS].Amount[0] == 0) {
        msg_box(no_more_bombs_text);
        no_more_bombs = true;
      }
    }

    break;
}
