/// @description obj_hud End Step Event

health_check_sound();

hud_update_low_health_pulse();
hud_update_secret_alert();

// These count towards the real values, so that hearts, magic and rupees change little by little
hud_update_health_refill();
hud_update_magic_refill();
hud_update_rupee_count();

hud_update_level_name();
hud_update_display_values();

if (global.speedrun)
  hud_update_speedrun_hash();
