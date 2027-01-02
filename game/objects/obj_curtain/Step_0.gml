/// @description obj_curtain Step Event

if (revealed && !revealed_done) {
  if (door_inst != noone) {
    sprite_index = asset_get_index("spr_curtain_" + string_lower(Location) + "_open_secret");
    door_inst.Status = DOOR_STATUS.OPEN;
    door_inst.update_status = true;
  } else {
    sprite_index = asset_get_index("spr_curtain_" + string_lower(Location) + "_open");
  }

  revealed_done = true;
}
