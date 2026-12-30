/// @description obj_boss_moldorm_tail Draw Event

pixel_render_dim(true, true, false, noone, 0, obj_boss_moldorm.state == ENEMY_STATE.HIT || obj_boss_moldorm.state == ENEMY_STATE.KILLED, global.knock_back_colors[obj_boss_moldorm.knock_back_color_frame]);

draw_self();

shader_reset();

