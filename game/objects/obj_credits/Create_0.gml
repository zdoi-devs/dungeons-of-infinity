/// @description obj_credits Create Event - Credits screen

tile_w = 32;
tile_h = 22;

box_w = tile_w * 8;
box_h = tile_h * 8;

x = (camera_get_view_width(view_camera[0]) - box_w) / 2;
y = 24;

alpha = 0;
alpha_speed = 0.02;

open = true;
close = false;
destroy = false;

text_surface_w = (box_w - 10) * 4;
text_surface_h = (box_h - 10) * 4;
text_surface = surface_create(text_surface_w, text_surface_h);
text_surface_x = (x * 4) + 20;
text_surface_y = (y * 4) + 20;

text_x = text_surface_w / 2;
text_y = text_surface_h;

text_speed = 1.25;

text_array = [];
array_push(text_array, "Credits");

repeat (2)
  array_push(text_array, "");
array_push(text_array, "Original Game:");
array_push(text_array, "The Legend of Zelda: A Link to the Past");
array_push(text_array, "Created by Nintendo 1991");
array_push(text_array, "Hiroshi Yamauchi, Shigeru Miyamoto,");
array_push(text_array, "Takashi Tezuka, Koji Kondo, and more...");

repeat (2)
  array_push(text_array, "");
array_push(text_array, "The Legend of Zelda: Dungeons of Infinity");
array_push(text_array, "Design, Programming, Dialogue:");
array_push(text_array, "Justin Bohemier");

repeat (2)
  array_push(text_array, "");
array_push(text_array, "Original Art and Sounds:");
array_push(text_array, "Nintendo");

repeat (2)
  array_push(text_array, "");
array_push(text_array, "Manual by:");
array_push(text_array, "Calico Stonewolf");

repeat (1)
  array_push(text_array, "");
array_push(text_array, "Additional Assets:");
array_push(text_array, "ALTTP Randomizer Community");
array_push(text_array, "Justin Bohemier");
array_push(text_array, "Riley O'Neail");
array_push(text_array, "Errors");
array_push(text_array, "Triston Tracy");
array_push(text_array, "Glasus");
array_push(text_array, "Castle");
array_push(text_array, "Void42");
array_push(text_array, "DJvenom");
array_push(text_array, "ChaosMiles07");
array_push(text_array, "IvyIvee");
array_push(text_array, "Jamie Brownhill");
array_push(text_array, "MalibuDarby");
array_push(text_array, "Sascha Naderer");
array_push(text_array, "Valenberg");
array_push(text_array, "Havi Averilla Xavier");
array_push(text_array, "Cheyenne Lysohirka");
array_push(text_array, "Kyrise");
array_push(text_array, "Deon");
array_push(text_array, "Derekfcc");

repeat (1)
  array_push(text_array, "");
array_push(text_array, "Created Using:");
array_push(text_array, "Gamemaker Studio 2");
array_push(text_array, "Tiled Editor by Thorbjorn Lindeijer");

repeat (1)
  array_push(text_array, "");
array_push(text_array, "Additional Libraries:");
array_push(text_array, "Input by Juju Adams & Alynne Keith");
array_push(text_array, "Xzip by XGASoft");

repeat (2)
  array_push(text_array, "");
array_push(text_array, "Special Thanks to:");
array_push(text_array, "Discord Staff & Community");
array_push(text_array, "Riley O'Neail");
array_push(text_array, "Shallow");
array_push(text_array, "Nikose");
array_push(text_array, "Triston Tracy");
array_push(text_array, "Castle");
array_push(text_array, "Errors");
array_push(text_array, "Void42");
array_push(text_array, "Charade");
array_push(text_array, "Murder Who");
array_push(text_array, "Xeonon");
array_push(text_array, "Kim09");
array_push(text_array, "TacoPete");
array_push(text_array, "MATrethewey");
array_push(text_array, "Mothula");
array_push(text_array, "Lostflake");
array_push(text_array, "ToDeleteAGeek");
array_push(text_array, "Haru Zulux");
array_push(text_array, "Brody Nekwinda");
array_push(text_array, "Cheyenne Lysohirka");
array_push(text_array, "Stephane Normandeau");
array_push(text_array, "Dan Joseph");

repeat (3)
  array_push(text_array, "");
array_push(text_array, "This has been an incredible journey,");
array_push(text_array, "thank you very much for playing!");

repeat (1)
  array_push(text_array, "");
array_push(text_array, "Justin Bohemier 2024");
array_push(text_array, "discord.gg/2FY2G63VXa ");

text_array_len = array_length(text_array);

text_array_h = text_array_len * 64;
text_y_max = -text_array_h + 480;

layer_set_visible(layer_get_id("Sparkles"), false);
layer_set_visible(layer_get_id("Instances"), false);

fx_bw = fx_create("_filter_greyscale");
fx_set_parameter(fx_bw, "g_Intensity", 0);
layer_set_fx("Effect_Contrast", fx_bw);

music = noone;
music_fade_time = (((1 / alpha_speed) / 60) * 1000) + 200;
