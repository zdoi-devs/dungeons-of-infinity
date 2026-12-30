/// @description obj_fairy_queen Create Event - Fairy queen who grants the wish of the wish stone

light_index = lighting_create_light(room_index, x, y - 8, 1.0, [0.8, 0.8, 0.8]);
lighting_update_light_rgb(room_index, light_index, [0.0, 0.0, 0.0]);
image_alpha = 0;
global.paused = true;
alarm[0] = 40;

move_camera1 = false;
move_camera2 = false;
move_camera3 = false;
camera_start_y = obj_camera.Y;

start_state = false;
spawning = false;
spawn_items = false;

item_inst1 = noone;
item_inst2 = noone;
