/// @description obj_enemy_zazak Alarm 0 Event - Decide what to do next

soldier_update_dir(head_dir);
enemy_update_state(enemy_link_in_sight(dir, sight_offset, sight_dist) && can_shoot ? ENEMY_STATE.SHOOTING : ENEMY_STATE.WALKING);
