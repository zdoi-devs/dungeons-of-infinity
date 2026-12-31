/// @description obj_credits Destroy Event

layer_set_visible(layer_get_id("Sparkles"), true);
layer_set_visible(layer_get_id("Instances"), true);

if (surface_exists(text_surface))
  surface_free(text_surface);
