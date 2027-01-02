/// @description obj_boss_lanmola Step Event

event_inherited();

if (knock_back_done || pre_destroyed) {
  enemy_update_state(ENEMY_STATE.JUMPING);
}

if (global.paused) {
  obj_pause();
  exit;
}

if (obj_boss_lanmola_c.alttp_logic && !obj_boss_lanmola_c.hit[section_index] && !obj_boss_lanmola_c.destroyed[section_index])
  enemy_recoil_link();

if (hit_started && hit_link_weapon_effect > 0 && !obj_boss_lanmola_c.hit[section_index] && !obj_boss_lanmola_c.destroyed[section_index]) {
  obj_boss_lanmola_c.hit[section_index] = true;
  obj_boss_lanmola_c.energy[section_index] = energy;

  if (energy <= ENEMY_ENERGY_CONSIDERED_DEAD) {
    if (obj_boss_lanmola_c.alttp_logic) {
      // The sections start to explode while it still flashes
      obj_boss_lanmola_c.alarm[section_index + 3] = LANMOLA_DEATH_FLASH_TIME;
      obj_boss_lanmola_c.alarm[section_index + 7] = LANMOLA_DEATH_EXPLODE_TIME;
      obj_boss_lanmola_c.destroy_init[section_index] = true;
    } else {
      obj_boss_lanmola_c.alarm[section_index + 3] = 120;
    }
    obj_boss_lanmola_c.destroyed[section_index] = true;
    obj_boss_lanmola_c.boss_count--;
    obj_boss_lanmola_c.heart_spawn_x = x;
    obj_boss_lanmola_c.heart_spawn_y = y_base;
    can_hurt_link = false;
    vx = 0;
    vy = 0;
    vz = 0;

    if (obj_boss_lanmola_c.boss_count <= 0) {
      with (obj_boss_lanmola_rock) {
        instance_destroy(id);
      }
      with (obj_cape) {
        instance_destroy(id);
      }
    }

    if (instance_exists(obj_boss_lanmola_c.dirt_splash_inst[section_index]))
      instance_destroy(obj_boss_lanmola_c.dirt_splash_inst[section_index]);
    sound_restart(SND_BOSS_DESTROY);
  } else {
    obj_boss_lanmola_c.alarm[section_index + 3] = 40;
    sound_restart(SND_BOSS_HIT);
  }
}

image_index = (obj_boss_lanmola_c.hit[section_index] ? obj_boss_lanmola_c.flash_frame : 0);

if (obj_boss_lanmola_c.destroyed[section_index])
  exit;

if (obj_boss_lanmola_c.alttp_logic) {
  lanmola_leap_step();
  exit;
}

// A hit at z == 0 can make the knockback code of the parent set vx and vy to 0. It has to keep moving, so set them
// every frame
vx = start_vx;
vy = start_vy;

lanmola_update();
lanmola_update_angle();
