/// @description obj_parse Alarm 0 Event - Parses every template class, saves the data file and closes

for (var _class_index = 0; _class_index < ROOM_TEMPLATE_CLASSES; _class_index++) {
  global.templates_room[_class_index] = array_create_2d(0, room_template_class_data[_class_index].sub_classes); // All templates are held in here
  global.templates_room_count[_class_index] = array_create(room_template_class_data[_class_index].sub_classes); // Count for each subclass
  global.room_template_section_layer_index[_class_index] = array_length(global.room_template_obj_types[_class_index]) + 1; // Layer index where the section layer is

  var _filename = FILE_ROOM_TEMPLATES_TILED + room_template_class_data[_class_index].file + ".json";
  var _buffer = buffer_load(_filename);
  room_templates_parse(_class_index, _buffer);
  buffer_delete(_buffer);
  _buffer = -1;
}

json_save(FILE_ROOM_TEMPLATES_PARSED, global.templates_room);

if (ROOM_TEMPLATE_SAVE_IMAGE_SHEET)
  room_templates_generate_image_sheet();

game_end();
