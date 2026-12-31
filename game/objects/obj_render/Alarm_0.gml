/// @description obj_render Alarm 0 Event - mosaic

mosaic_amount_index += mosaic_amount_dir;

mosaic_amount = mosaic_amounts[mosaic_amount_index];

if (mosaic_amount_dir == 1 && mosaic_amount_index == array_length(mosaic_amounts) - 1)
  mosaic_amount_dir = -1;
if (mosaic_amount_dir == -1 && mosaic_amount_index == 0) {
  mosaic_amount_dir = 1;
  global.mosaic_do = false;
  exit;
}

alarm[0] = mosaic_delay;
