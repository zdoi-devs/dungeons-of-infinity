/// @description obj_inventory End Step Event - Slide the bags

var _bags = global.inventory.Bags;
var _main_bag = _bags[INVENTORY_BAG.MAIN];
var _bag_selected = global.inventory.SlotSelected[0];
var _slot_selected = global.inventory.SlotSelected[1];

// Holding strafe fans out every bag, letting go closes them again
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
  var _bag = _bags[_bag_index];
  if (_bag_index == INVENTORY_BAG.MAIN || _bag_index == _bag_selected || !_bag.Owns)
    continue;

  if (_fan_inventory)
    _bag.Status = INVENTORY_BAG_STATUS.OPENING;
  else if (fan == INVENTORY_FAN_STATUS.CLOSE)
    _bag.Status = INVENTORY_BAG_STATUS.CLOSING;
}

// Open the bag whose slot is selected in the first row of the main bag. This comes after the fan, so
// that the bag stays open when the others close
if (_bag_selected == INVENTORY_BAG.MAIN && _slot_selected < _main_bag.Columns) {
  if (_bags[_slot_selected].Status != INVENTORY_BAG_STATUS.OPEN)
    _bags[_slot_selected].Status = INVENTORY_BAG_STATUS.OPENING;
}

// The bags above the main bag overlap if there is one in the middle, or one on both sides.
// Then the outer ones move apart while fanned out
var _is_fan_wide = _bags[INVENTORY_BAG.BOMBS].Owns || (_bags[INVENTORY_BAG.FOOD].Owns && _bags[INVENTORY_BAG.PENDANTS].Owns);

for (var _bag_index = 0; _bag_index < INVENTORY_BAGS; _bag_index++) {
  var _bag = _bags[_bag_index];

  // Close the bag once the selector is somewhere else in the main bag
  if (_bag.Status == INVENTORY_BAG_STATUS.OPEN && _bag_index != INVENTORY_BAG.MAIN &&
    _bag_selected == INVENTORY_BAG.MAIN && _slot_selected != _bag_index) {
    _bag.Status = INVENTORY_BAG_STATUS.CLOSING;
  }

  var _position_dir = 0;
  if (_bag.Status == INVENTORY_BAG_STATUS.OPENING)
    _position_dir = 1;
  else if (_bag.Status == INVENTORY_BAG_STATUS.CLOSING)
    _position_dir = -1;

  _bag.Position = clamp(_bag.Position + (open_speed * _position_dir), 0, 1);

  if (_bag.Position == 0)
    _bag.Status = INVENTORY_BAG_STATUS.CLOSED;
  else if (_bag.Position == 1)
    _bag.Status = INVENTORY_BAG_STATUS.OPEN;

  var _fan_shift_x = 0;
  if (_is_fan_wide) {
    if (_bag_index == INVENTORY_BAG.FOOD)
      _fan_shift_x = fan_position * -fan_x_offset;
    else if (_bag_index == INVENTORY_BAG.PENDANTS)
      _fan_shift_x = fan_position * fan_x_offset;
  }

  _bag.X = lerp(_bag.X1 + _fan_shift_x, _bag.X2 + _fan_shift_x, _bag.Position);
  _bag.Y = lerp(_bag.Y1, _bag.Y2, _bag.Position);
}

if (_main_bag.Status == INVENTORY_BAG_STATUS.CLOSED)
  instance_destroy();
