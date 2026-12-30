/// @description obj_rod_charger Step Event

light_frame = (light_frame + 6) mod 360;
light_radius = base_light_radius + (dsin(light_frame) * 0.075);
lighting_update_light_radius(room_index, light_index, light_radius);

if (INVENTORY_NO_ITEM_IS_EQUIPED || obj_link.facing != DIR_DOWN) {
  rod_inserted = false;
  exit;
}

if (INVENTORY_EQUIPED_ITEM.ItemClass == ITEM_CLASS.ROD) {
  if (instance_place(x, y - 4, obj_link) != noone) {
    if (!rod_inserted || rod_index != INVENTORY_EQUIPED_ITEM.ItemIndex) {
      audio_play_sound(snd_arrow_shoot, 1, false);
      audio_play_sound(snd_crystal_hit, 1, false);
      rod_index = INVENTORY_EQUIPED_ITEM.ItemIndex;
      magic_cost = MAGIC_AMOUNT_MAX / global.max_rod_charge[rod_index];
      rod_inserted = true;
    }
  } else {
    rod_inserted = false;
  }
} else {
  rod_inserted = false;
}

if (global.paused || obj_link.state == LINK_STATE.HIT)
  exit;

if (rod_inserted) {
  if (input_check("action")) {
    if (can_add_shot) {
      if (INVENTORY_EQUIPED_ITEM.Amount >= global.max_rod_charge[rod_index]) {
        if (!fill_error) {
          msg_box(text_get("rod_charger.max_charge"),, snd_error);
          fill_error = true;
        }
      } else if (magic_use(magic_cost) > 0) {
        INVENTORY_EQUIPED_ITEM.Amount += 1;
        audio_play_sound(snd_rod_charger, 1, false);
        can_add_shot = false;
        alarm[0] = charge_delay;
      } else {
        if (!fill_error) {
          msg_box(text_get("rod_charger.not_enough_magic"),, snd_error);
          fill_error = true;
        }
      }
    }
  } else {
    can_add_shot = true;
    fill_error = false;
  }
}

charge_color = (charge_color + 1) mod 3;
