atom/movable/proc/JumpTo(turf/NewLoc)
	var
		xl=(x-usr.x)*32
		yl=(y-usr.y)*32
		step=xl/16
		acc=8+yl/15
	while(xl!=usr.pixel_x)
		pixel_x+=step
		pixel_y+=acc
		acc--
		sleep(1)
	loc=src
	pixel_x=0
	pixel_y=0


