/// @description obj_intro Alarm 3 Event - Rain

var _range_x1 = obj_camera.X;
var _range_x2 = obj_camera.X + CAM_W;
var _range_y1 = obj_camera.Y;
var _range_y2 = obj_camera.Y + CAM_H;
repeat (irandom_range(2, 4)) {
  instance_create_layer(irandom_range(_range_x1, _range_x2), irandom_range(_range_y1, _range_y2), "ObjsHighest", obj_rain_splash);
}
alarm[3] = irandom_range(1, 5);
