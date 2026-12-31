/// @description obj_intro Alarm 5 Event - Leaves blow past

var _range_x1 = obj_camera.X;
var _range_x2 = obj_camera.X + (CAM_W * 1.5);
repeat (irandom_range(1, 3)) {
  instance_create_layer(irandom_range(_range_x1, _range_x2), obj_camera.Y, "ObjsHighest", obj_leaf_outside);
}
alarm[5] = irandom_range(1, 40);
