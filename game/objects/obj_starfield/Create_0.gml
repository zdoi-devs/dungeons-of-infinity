/// @description obj_starfield Create Event - Scrolling starfield

stars[0] = ds_grid_create(2, 0); // Furthest layer, slowest
stars[1] = ds_grid_create(2, 0);
stars[2] = ds_grid_create(2, 0); // Closest layer, fastest

travel_speed[0] = 0.3;
travel_speed[1] = 0.6;
travel_speed[2] = 1.2;

init_stars = true;
