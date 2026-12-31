/// @description obj_link_death Alarm 4 Event - Leave the game over screen

// Feather disable GM2064
instance_create_layer(0, 0, "System", obj_quit, { quit_to: selector_index });
