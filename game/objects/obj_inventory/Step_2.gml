/// @description obj_inventory End Step Event

var _bag_selected = global.inventory.SlotSelected[0];
var _slot_selected = global.inventory.SlotSelected[1];

var _fan_inventory = input_check("strafe");

if (_fan_inventory) {
  fan = INVENTORY_FAN_STATUS.OPEN;
  fan_position += open_speed;
} else {
  if (fan == INVENTORY_FAN_STATUS.OPEN)
    fan = INVENTORY_FAN_STATUS.CLOSE;
  fan_position -= open_speed;
}
fan_position = clamp(fan_position, 0, 1);
if (fan_position == 0)
  fan = INVENTORY_FAN_STATUS.NONE;

for (var _bag_index = 0; _bag_index < INVENTORY_BAGS; _bag_index++) {
  if (_bag_index == INVENTORY_BAG.MAIN || _bag_index == _bag_selected)
    continue;

  var _bag = global.inventory.Bags[_bag_index];

  if (!_bag.Owns)
    continue;

  if (_fan_inventory) {
    _bag.Status = INVENTORY_BAG_STATUS.OPENING;
  } else if (fan == INVENTORY_FAN_STATUS.CLOSE) {
    _bag.Status = INVENTORY_BAG_STATUS.CLOSING;
  }
}

if (_bag_selected == INVENTORY_BAG.MAIN && _slot_selected < global.inventory.Bags[INVENTORY_BAG.MAIN].Columns) {
  var _bag = global.inventory.Bags[_slot_selected];
  if (_bag.Status != INVENTORY_BAG_STATUS.OPEN)
    _bag.Status = INVENTORY_BAG_STATUS.OPENING;
}

for (var _bag_index = 0; _bag_index < INVENTORY_BAGS; _bag_index++) {
  var _bag = global.inventory.Bags[_bag_index];

  var _position_dir = 0;

  _fan_shift_x = 0;

  switch (_bag.Status) {
    case INVENTORY_BAG_STATUS.OPEN:
      if (_bag_index != INVENTORY_BAG.MAIN && _bag_selected == INVENTORY_BAG.MAIN && _slot_selected != _bag_index) {
        _bag.Status = INVENTORY_BAG_STATUS.CLOSING;
        _position_dir = -1;
      }
      break;

    case INVENTORY_BAG_STATUS.CLOSED:

      break;

    case INVENTORY_BAG_STATUS.OPENING:
      _position_dir = 1;
      break;

    case INVENTORY_BAG_STATUS.CLOSING:
      _position_dir = -1;
      break;
  }

  _bag.Position += (open_speed * _position_dir);
  _bag.Position = clamp(_bag.Position, 0, 1);

  if (_bag.Position == 0) {
    _bag.Status = INVENTORY_BAG_STATUS.CLOSED;
  } else if (_bag.Position == 1) {
    _bag.Status = INVENTORY_BAG_STATUS.OPEN;
  }

  // Shift the food and pendant bags if bomb bag or both the food and pendant bags are owed
  if (global.inventory.Bags[INVENTORY_BAG.BOMBS].Owns || (global.inventory.Bags[INVENTORY_BAG.FOOD].Owns && global.inventory.Bags[INVENTORY_BAG.PENDANTS].Owns)) {
    switch (_bag_index) {
      case INVENTORY_BAG.FOOD:
        _fan_shift_x = fan_position * -fan_x_offset;
        break;
      case INVENTORY_BAG.PENDANTS:
        _fan_shift_x = fan_position * fan_x_offset;
        break;
    }
  }

  _bag.X = lerp(_bag.X1 + _fan_shift_x, _bag.X2 + _fan_shift_x, _bag.Position);
  _bag.Y = lerp(_bag.Y1, _bag.Y2, _bag.Position);
}

if (global.inventory.Bags[INVENTORY_BAG.MAIN].Status == INVENTORY_BAG_STATUS.CLOSED)
  instance_destroy();
