/// @description obj_boss_lanmola_rock Create Event - Rock thrown up by a Lanmola

event_inherited();

// In ALttP it tumbles instead, see the Draw event
alttp_visuals = obj_boss_lanmola_c.alttp_visuals;
timer = 0;
if (!alttp_visuals) {
  image_xscale = choose(-1, 1);
  image_yscale = choose(-1, 1);
}

damage = 2;

enemy = true;
