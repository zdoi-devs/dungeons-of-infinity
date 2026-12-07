if global.Speedrun{
	buffer_delete(pix_buf);
	if (surface_exists(pix_surf)){ 
		surface_free(pix_surf);
	}
}