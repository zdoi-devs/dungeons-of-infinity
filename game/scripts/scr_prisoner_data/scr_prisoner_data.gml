enum PRISONER {
  LETTER,
  JUSTIN,
  WITCH,
  GAMES,
  LAWYER,
  HUNGRY,
  WARRANTY,
  THIEF,
  WOMAN,
  FORTUNE_TELLER,
  ASLEEP,
  WET_BANDITS,
  DEAD1,
  DEAD2,
  DEAD3
}
#macro PRISONER_IDS 15

enum PRISONER_STATE {
  SITTING,
  WALKING,
  TALKING
}

global.dialogue_prisoner[PRISONER.DEAD1][0] = "prisoner.dead1.1";
global.dialogue_prisoner[PRISONER.DEAD2][0] = "prisoner.dead2.1";
global.dialogue_prisoner[PRISONER.DEAD3][0] = "prisoner.dead3.1";

global.dialogue_prisoner[PRISONER.WOMAN][0] = "prisoner.woman.1";
global.dialogue_prisoner[PRISONER.WOMAN][1] = "prisoner.woman.2";

var i = 0;
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "prisoner.fortune_teller.1";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "prisoner.fortune_teller.2";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "prisoner.fortune_teller.3";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "prisoner.fortune_teller.4";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "prisoner.fortune_teller.5";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "prisoner.fortune_teller.6";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "prisoner.fortune_teller.7";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "prisoner.fortune_teller.8";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "prisoner.fortune_teller.9";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "prisoner.fortune_teller.10";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "prisoner.fortune_teller.11";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "prisoner.fortune_teller.12";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "prisoner.fortune_teller.13";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "prisoner.fortune_teller.14";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "prisoner.fortune_teller.15";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "prisoner.fortune_teller.16";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "prisoner.fortune_teller.17";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "prisoner.fortune_teller.18";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "prisoner.fortune_teller.19";

global.dialogue_prisoner[PRISONER.ASLEEP][0] = "prisoner.asleep.1";
global.dialogue_prisoner[PRISONER.ASLEEP][1] = "prisoner.asleep.2";
global.dialogue_prisoner[PRISONER.ASLEEP][2] = "prisoner.asleep.3";

global.dialogue_prisoner[PRISONER.LAWYER][0] = "prisoner.lawyer.1";
global.dialogue_prisoner[PRISONER.LAWYER][1] = "prisoner.lawyer.2";

global.dialogue_prisoner[PRISONER.HUNGRY][0] = "prisoner.hungry.1";
global.dialogue_prisoner[PRISONER.HUNGRY][1] = "prisoner.hungry.2";
global.dialogue_prisoner[PRISONER.HUNGRY][2] = "prisoner.hungry.3";

global.dialogue_prisoner[PRISONER.WITCH][0] = "prisoner.witch.1";
global.dialogue_prisoner[PRISONER.WITCH][1] = "prisoner.witch.2";
global.dialogue_prisoner[PRISONER.WITCH][2] = "prisoner.witch.3";
global.dialogue_prisoner[PRISONER.WITCH][3] = "prisoner.witch.4";

global.dialogue_prisoner[PRISONER.WARRANTY][0] = "prisoner.warranty.1";

global.dialogue_prisoner[PRISONER.THIEF][0] = "prisoner.thief.1";
global.dialogue_prisoner[PRISONER.THIEF][1] = "prisoner.thief.2";
global.dialogue_prisoner[PRISONER.THIEF][2] = "prisoner.thief.3";

i = 0;
global.dialogue_prisoner[PRISONER.GAMES][i++] = "prisoner.games.1";
global.dialogue_prisoner[PRISONER.GAMES][i++] = "prisoner.games.2";
global.dialogue_prisoner[PRISONER.GAMES][i++] = "prisoner.games.3";
global.dialogue_prisoner[PRISONER.GAMES][i++] = "prisoner.games.4";
global.dialogue_prisoner[PRISONER.GAMES][i++] = "prisoner.games.5";
global.dialogue_prisoner[PRISONER.GAMES][i++] = "prisoner.games.6";

global.dialogue_prisoner[PRISONER.JUSTIN][0] = "prisoner.justin.1";
global.dialogue_prisoner[PRISONER.JUSTIN][1] = "prisoner.justin.2";
global.dialogue_prisoner[PRISONER.JUSTIN][2] = "prisoner.justin.3";

global.dialogue_prisoner[PRISONER.WET_BANDITS][0] = "prisoner.wet_bandits.1";
global.dialogue_prisoner[PRISONER.WET_BANDITS][1] = "prisoner.wet_bandits.2";
global.dialogue_prisoner[PRISONER.WET_BANDITS][2] = "prisoner.wet_bandits.3";

global.dialogue_prisoner_letter_intro = "prisoner.pezo.letter_intro";
global.dialogue_prisoner_letter_no = "prisoner.pezo.letter_no";
global.dialogue_prisoner_letter_yes1 = "prisoner.pezo.letter_yes1";
global.dialogue_prisoner_letter_yes2 = "prisoner.pezo.letter_yes2";
global.dialogue_prisoner_gave_letter = "prisoner.pezo.gave_letter";
global.dialogue_prisoner_got_fortune = "prisoner.fortune_teller.done";
