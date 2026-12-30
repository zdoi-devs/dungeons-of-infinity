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

global.dialogue_prisoner[PRISONER.DEAD1][0] = "...\\\\\\Looks like she's dead...";
global.dialogue_prisoner[PRISONER.DEAD2][0] = "...\\\\\\Looks like she's dead...";
global.dialogue_prisoner[PRISONER.DEAD3][0] = "...\\\\\\Looks like he's dead...";

global.dialogue_prisoner[PRISONER.WOMAN][0] = "I have 13 sons at home, I hope they are ok.";
global.dialogue_prisoner[PRISONER.WOMAN][1] = "Their names are Marky, Ricky, Danny, Terry, Mikey, Davey, Timmy, Tommy, Joey, Robby, Johnny, Brian, and Will.";

var i = 0;
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "The older you get, the better you were.";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "Some days you are the pigeon, some days you are the statue. Today, bring an umbrella.";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "A wise person never tries to get even. A wise person gets odder.";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "Catch on fire with enthusiasm and people will come from miles to watch you burn.";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "To truly find yourself you should play hide and seek alone.";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "Two days from now, tomorrow will be yesterday.";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "You will soon have an out-of-money experience.";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "When working towards the solution of a problem, it always helps if you know the answer.";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "Your inferiority complex is not good enough. Try harder.";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "You are cleverly disguised as a responsible adult.";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "You don’t have to be faster than the bear, you just have to be faster than the slowest guy running from it.";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "I see money in your future...it is not yours though.";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "Hard work pays off in the future. Laziness pays off now.";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "If at first you don’t succeed, skydiving is not for you.";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "If you think nobody cares you are alive, try missing a couple of car payments.";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "The early bird gets the worm but the second mouse gets the cheese.";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "He who laughs at himself never runs out of things to laugh at.";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "The easiest way to find a lost object is to buy a replacement.";
global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][i++] = "The wise man is the one that makes you think he is dumb.";

global.dialogue_prisoner[PRISONER.ASLEEP][0] = "I used to live under a bridge.";
global.dialogue_prisoner[PRISONER.ASLEEP][1] = "Hey, I remember you, didn't I give you a bottle once?";
global.dialogue_prisoner[PRISONER.ASLEEP][2] = "Ya, that was my old pee bottle, I hope you were able to make use of it.";

global.dialogue_prisoner[PRISONER.LAWYER][0] = "Are you my lawyer? They said they would send for him. I don't think they will.";
global.dialogue_prisoner[PRISONER.LAWYER][1] = "I've been wrongfully accused. The justice system is corrupt in Hyrule.";

global.dialogue_prisoner[PRISONER.HUNGRY][0] = "They don't feed us enough here.";
global.dialogue_prisoner[PRISONER.HUNGRY][1] = "I'm craving burgers and fries.";
global.dialogue_prisoner[PRISONER.HUNGRY][2] = "I could use a glass of Lon-Lon milk.";

global.dialogue_prisoner[PRISONER.WITCH][0] = "They locked me up because they think I'm a witch. How absurd!";
global.dialogue_prisoner[PRISONER.WITCH][1] = "Just because I have a black cat and I eat toad stew doesn't mean I'm a witch.";
global.dialogue_prisoner[PRISONER.WITCH][2] = "Ok, I also own a magical broom, so I can see why they might think that.";
global.dialogue_prisoner[PRISONER.WITCH][3] = "Ok fine, I'm a witch.";

global.dialogue_prisoner[PRISONER.WARRANTY][0] = "Hi, I've been trying to reach you about your car's extended warranty.";

global.dialogue_prisoner[PRISONER.THIEF][0] = "What are you looking at?!";
global.dialogue_prisoner[PRISONER.THIEF][1] = "Beat it kid!";
global.dialogue_prisoner[PRISONER.THIEF][2] = "If these bars weren't here, I would sooo bump into you, causing your possessions to fly all over. Then I would take them.";

i = 0;
global.dialogue_prisoner[PRISONER.GAMES][i++] = "I am Error.";
global.dialogue_prisoner[PRISONER.GAMES][i++] = "Don't look into the death star, or you will die!";
global.dialogue_prisoner[PRISONER.GAMES][i++] = "All your base are belong to us!";
global.dialogue_prisoner[PRISONER.GAMES][i++] = "You have dysentery.";
global.dialogue_prisoner[PRISONER.GAMES][i++] = "Our princess is in another castle.";
global.dialogue_prisoner[PRISONER.GAMES][i++] = "What is a man? A miserable little pile of secrets.";

global.dialogue_prisoner[PRISONER.JUSTIN][0] = "Hi, I'm Justin, the game's creator. Nintendo put me in jail because they don't like people making games using their assets.";
global.dialogue_prisoner[PRISONER.JUSTIN][1] = "I hid many secrets in the rebel village. I hope you will find them all.";
global.dialogue_prisoner[PRISONER.JUSTIN][2] = "It’s dangerous to go alone, take this!";

global.dialogue_prisoner[PRISONER.WET_BANDITS][0] = "Marv, you did it again didn't you?\\You left the water running.\\What's wrong with you, I told you\\not to do it!\\\\\\(Marv) Harry, it's our calling card!\\All the great ones leave their\\mark. We're the wet bandits!\\(Harry) You're sick, Marv.";
global.dialogue_prisoner[PRISONER.WET_BANDITS][1] = "What are you starring at, kid? I'll snap off your cajones and boil them in motor oil!";
global.dialogue_prisoner[PRISONER.WET_BANDITS][2] = "Yeah kid, I'm gonna smash your face with an iron, and shove a nail through your foot!";

global.dialogue_prisoner_letter_intro = "Hello young lad, my name is Pezo, could I ask you for a favor?";
global.dialogue_prisoner_letter_no = "Ok, thanks anyways, goodbye my friend.";
global.dialogue_prisoner_letter_yes1 = "Great! I have a friend who lives in the rebel village, she is ill and I can only assume she is on her last breath. Could you deliver a letter to her?";
global.dialogue_prisoner_letter_yes2 = "Thank you! Here is the letter. You will find the rebel village through the catacombs and below the sewers. Stay safe and farewell!";
global.dialogue_prisoner_gave_letter = "Please deliver my letter to my friend. You will find her in the rebel village. Thank you.";
global.dialogue_prisoner_got_fortune = "Only 1 fortune allowed, good luck to you.";
