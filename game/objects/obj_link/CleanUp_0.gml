/// @description obj_link Clean Up Event

ds_list_destroy(collided_obj_list);
ds_list_destroy(collided_wall_list);
instance_destroy(hit_box);

link_sprites_destroy();
