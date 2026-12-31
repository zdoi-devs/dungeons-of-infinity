/// @description obj_enemy_soldier_simple Alarm 0 Event - Decide what to do next

soldier_update_dir(head_dir);
enemy_update_state(enemy_link_in_sight(dir, sight_offset, sight_dist) ? ENEMY_STATE.RUNNING : ENEMY_STATE.WALKING);
