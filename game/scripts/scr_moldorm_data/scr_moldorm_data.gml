enum MOLDORM_SECTION {
  BODY_L1,
  BODY_L2,
  BODY_S,
  TAIL
}

// Values of the "ALttP Moldorm" QoL option, taken from A Link to the Past. Times are in frames. Angles go from 0
// to 15, clockwise. 0 is right, 4 is down.

enum MOLDORM_MOVE {
  STRAIGHT,
  TURN,
  CHARGE // Turning until it faces Link
}

#macro MOLDORM_TRAIL_SIZE 128 // Places of the head to remember, for the sections that follow it
#macro MOLDORM_LOW_ENERGY 0.25 // It moves faster with less than this part of its energy left
#macro MOLDORM_TURN_DELAY 4 // Frames until it turns by another angle
#macro MOLDORM_CHARGE_SPEED 31 // Only used to find the angle to Link
#macro MOLDORM_CHARGE_TIME 48 // How long it goes straight once it faces Link

#macro MOLDORM_FLASH_TIME 30
#macro MOLDORM_STUN_TIME 80
#macro MOLDORM_TAIL_SAFE_TIME 64 // The tail can't be hit until this long after the stun
#macro MOLDORM_HEAD_SQUEEZE_TIME 48

#macro MOLDORM_DEATH_SECTION_TIME 96 // Until the tail explodes, the first of the sections
#macro MOLDORM_DEATH_SECTION_DELAY 16
#macro MOLDORM_DEATH_HEAD_TIME 200 // Until the explosions around the head start
#macro MOLDORM_DEATH_HEAD_DELAY 8
#macro MOLDORM_DEATH_FLICKER_TIME 273 // Until the head flickers
#macro MOLDORM_DEATH_GONE_TIME 321 // Until the head is gone
#macro MOLDORM_DEATH_END_TIME 352

// Speed to the right for each angle, normal and faster, in 1/16 pixels per frame. Speed down is 4 angles behind
global.moldorm_speeds = [
  [24, 22, 17, 9, 0, -9, -17, -22, -24, -22, -17, -9, 0, 9, 17, 22],
  [36, 33, 25, 13, 0, -13, -25, -33, -36, -33, -25, -13, 0, 13, 25, 33]
];

// How many places behind the head each MOLDORM_SECTION is
global.moldorm_section_delays = [16, 28, 40, 48];

// Where an eye is for each angle, from the middle of the head
global.moldorm_eye_x = [16, 15, 12, 6, 0, -6, -12, -13, -16, -13, -12, -6, 0, 6, 12, 15];
global.moldorm_eye_y = [0, 6, 12, 15, 16, 15, 12, 6, 0, -6, -12, -13, -16, -13, -12, -6];
