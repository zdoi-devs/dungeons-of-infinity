/// @description obj_pickup_obj Draw Event

var _picked_up = (state == PICKUP_OBJ_STATE.PICKED_UP);
var _lighting = (Lighting && (!_picked_up || global.inventory.ItemData[ITEM_CLASS.LAMP].Index == -1));

pixel_render_dim(_lighting, _lighting, false, noone, 0, false, []);

if (draw_shadow)
  draw_sprite(spr_shadow_large, 0, x, y_base);

draw_sprite(sprite_index, Index, x, y);

if (!_picked_up)
  obj_draw_in_water(false);

shader_reset();

