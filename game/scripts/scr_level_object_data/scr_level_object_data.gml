#macro PAUSE_OBJ if(global.paused){ obj_pause(); exit;}else image_speed = last_image_speed
#macro PAUSE_IMAGE image_speed = (global.paused ? 0 : last_image_speed)
#macro PAUSE_IMAGE_EXIT if(global.paused){ image_speed = 0; exit; }else image_speed = last_image_speed
