/// @description obj_boss_aghanim Alarm 2 Event - Throw the next bomb

if (bomb_index >= bombs_total) {
  script_next = true;
  exit;
}

image_index = 2 + (bomb_index mod 2);

var _hand_pos_x, _hand_pos_y;
switch (image_index) {
  case 2: // Left
    _hand_pos_x = x + global.aghanim_hand_pos[dir][0];
    _hand_pos_y = y + global.aghanim_hand_pos[dir][1];
    break;
  case 3: // Righty
    _hand_pos_x = x + global.aghanim_hand_pos[dir][2];
    _hand_pos_y = y + global.aghanim_hand_pos[dir][3];
}

instance_create_layer(_hand_pos_x, _hand_pos_y, effect_layer(UPPER), obj_sword_beam_hit);

var _bomb_x = move_pos_x[bomb_pos_index[bomb_index] mod 3];
var _bomb_y = move_pos_y[bomb_pos_index[bomb_index] div 3];

aghanim_drop_bomb(_bomb_x + irandom_range(-16, 16), _bomb_y + irandom_range(-16, 16));

bomb_index++;

alarm[2] = bomb_delay;
