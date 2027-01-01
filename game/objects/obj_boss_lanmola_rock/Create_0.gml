/// @description obj_boss_lanmola_rock Create Event - Rock thrown up by a Lanmola

event_inherited();

// In ALttP it tumbles instead, see the Draw event
is_alttp = obj_boss_lanmola_c.is_alttp;
timer = 0;
if (!is_alttp) {
  image_xscale = choose(-1, 1);
  image_yscale = choose(-1, 1);
}

damage = 2;

enemy = true;
