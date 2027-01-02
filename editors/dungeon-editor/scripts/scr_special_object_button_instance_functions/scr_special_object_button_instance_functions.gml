/// @function special_object_buttons_refresh()
/// @desc Shows the special objects that the open dungeon class can use.
/// @self Id.Instance
function special_object_buttons_refresh() {
  btn_section_key.visible = false;
  btn_section_crystal.visible = false;
  btn_section_door_switch.visible = false;
  btn_section_enemy_trap.visible = false;
  btn_section_warp.visible = false;
  btn_section_special_room.visible = false;
  btn_section_boss.visible = false;
  btn_section_house.visible = false;
  btn_section_jail.visible = false;
  btn_section_jail_key.visible = false;
  btn_room[2][2].visible = true;

  switch (global.dungeon_class) {
    case DUNGEON_CLASS.CASTLE:
      btn_section_key.visible = true;
      btn_section_special_room.visible = true;
      break;

    case DUNGEON_CLASS.CASTLE_BASEMENT:
      btn_section_key.visible = true;
      btn_section_door_switch.visible = true;
      btn_section_special_room.visible = true;
      break;
    case DUNGEON_CLASS.CASTLE_JAILS:
      btn_section_key.visible = true;
      btn_section_door_switch.visible = true;
      btn_section_enemy_trap.visible = true;
      btn_section_special_room.visible = true;
      btn_section_boss.visible = true;
      btn_section_jail.visible = true;
      btn_section_jail_key.visible = true;
      break;
    case DUNGEON_CLASS.CATACOMBS_SEWERS:
      btn_section_key.visible = true;
      btn_section_crystal.visible = true;
      btn_section_door_switch.visible = true;
      btn_section_enemy_trap.visible = true;
      btn_section_special_room.visible = true;
      break;
    case DUNGEON_CLASS.BOSSES_RUINS:
      btn_section_key.visible = true;
      btn_section_crystal.visible = true;
      btn_section_door_switch.visible = true;
      btn_section_enemy_trap.visible = true;
      btn_section_warp.visible = true;
      btn_section_special_room.visible = true;
      btn_section_boss.visible = true;
      break;
    case DUNGEON_CLASS.AGHANIM:
      btn_section_key.visible = true;
      btn_section_crystal.visible = true;
      btn_section_door_switch.visible = true;
      btn_section_enemy_trap.visible = true;
      btn_section_warp.visible = true;
      btn_section_special_room.visible = true;
      break;
    case DUNGEON_CLASS.SPECIAL:
      btn_section_special_room.visible = true;
      btn_section_house.visible = true;
      btn_room[2][2].visible = true;
      break;
  }
}
