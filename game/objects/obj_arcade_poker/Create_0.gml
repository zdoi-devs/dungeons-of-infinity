/// @description obj_arcade_poker Create Event - Video poker machine

event_inherited();

cam_w = 200;
cam_h = 150;

room_w = cam_w;
room_h = cam_h;

cam_w_2 = cam_w / 2;
cam_h_2 = cam_h / 2;
cam_w_3 = cam_w / 3;
cam_h_3 = cam_h / 3;
cam_w_4 = cam_w / 4;
cam_h_4 = cam_h / 4;

mini_screen_sprite = spr_arcade_screen_poker;

game_state = POKER_STATE.IDLE;
game_ready = true;
game_ready_delay = 10;

bet = 0;
hold_pos = 0;
held_cards = array_create(5, false);

win_mul = [0, 1, 2, 3, 5, 8, 15, 30, 80, 500];
win_amount = 0;
win_sound = noone;

deck = ds_list_create();
poker_init_deck();
for (var i = 0; i < 5; i++) {
  poker_pick_card(i);
}

deal_card_index = 0;
deal_delay = 10;

current_hand = POKER_HAND.NOTHING;
current_hand_str = "";
