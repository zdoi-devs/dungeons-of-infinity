/// @description obj_villager_treasure_boy Create Event - Boy next to a locked door

event_inherited();

// We need to know the king's door inst to detect if it was open. If so use response dialogue
door_inst = collision_rectangle(x - 64, y - 48, x, y, obj_door, false, true);
