// Without this object nothing refills the queue, so end everything cleanly.
spc_sfx_stop();
spc_stop();
__spc_close_queue();
__spc_close_output();
