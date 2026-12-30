/// @description obj_intro Alarm 0 Event - Leaves blow in

var _range_x1 = obj_camera.X + 8;
var _range_x2 = obj_camera.X + (CAM_W * 1.5);
repeat (irandom_range(3, 6)) {
  instance_create_layer(irandom_range(_range_x1, _range_x2), irandom_range(obj_camera.Y - 64, obj_camera.Y), "ObjsHighest", obj_rain_drop);
}
alarm[0] = 2;
