obj/G/saddle

mob/animal
	horse
		icon='horse.dmi'
		icon_state="base"
		hairstyle="bald"
		var/tmp/image/head
		pri_clr="brown"
		sec_clr="black"
		shadow_name = "";
		var/tmp/mob/rider
		var/tmp/obj/saddle
		var/tmp
			acceleration=0.35
			speed=0
			topspeed=5
			turnspeed=2.1
			deacceleration=0.5
			drivein=2
		factiontag="Tame"
		pixel_x=-12
		New()
			..()
			while(initializing){sleep(20)}
			pri_clr=pick("brown","light brown","dark brown","sepia","dark sepia","light sepia",\
				"sienna","dark sienna","light sienna","black","white","gray","dark gray","light gray")
			sec_clr=pri_clr
			while(sec_clr==pri_clr)
				sec_clr=pick("dark brown","dark sepia","dark sienna","black","dark gray")
			ter_clr=pick("brown","light brown","dark brown","sepia","dark sepia","light sepia",\
				"sienna","dark sienna","light sienna","black","white","gray","dark gray","light gray")
			hairstyle=pick("bald")
			LightInitialize()

		Click()
			usr<<"[pri_clr];[sec_clr];[ter_clr]"
			rider = usr
			overlays+=rider
			//rider.loc = loc
			//rider.dir = dir

		LightInitialize()
			sourcei="[initial(icon)]"
			ReSwapColors()
			overlays = null
			overlays += new /icon(icon,"hair")
			//head = new(icon,,"[hairstyle]",layer+2,)

		EventCycle(world_time)
			..()
			//if(!(world_time%50))
			//	drivein=pick(EAST, WEST, NORTH, SOUTH)
			//if(!(world_time%(16-topspeed*2)))
			//	Drive(drivein)
			//	Move(get_step(src,dir))

		Move(NewLoc)
			var/D1=dir
			..()
			if(dir!=D1&&head)
				overlays=null
				switch(dir)
					if(EAST)
						head.layer=6
						if(rider)
							rider.pixel_x=8
							rider.pixel_y=14
						//layer=4
					if(WEST)
						head.layer=6
						if(rider)
							rider.pixel_x=12
							rider.pixel_y=14
						//layer=4
					if(NORTH)
						head.layer=4.1
						if(rider)
							rider.pixel_x=10
							rider.pixel_y=14
						//layer=4
					if(SOUTH)
						head.layer=6
						if(rider)
							rider.pixel_x=10
							rider.pixel_y=14
						//layer=4
				overlays+=head
				if(rider)
					//rider.loc = NewLoc
					rider.dir = dir
					overlays+=rider


		/*North()
			Drive(1)
		South()
			Drive(2)
		East()
			Drive(4)
		West()
			Drive(8)*/
		proc/Drive(direction)
			if(dir==direction)
				speed=min(speed+acceleration,topspeed)
				//for(var/i=1; i<=speed; i++)    //do step here
				//	Move(get_step(loc,dir))
			else if(dir==turn(direction,90) || dir==turn(direction,-90))
				speed=max(0,speed-deacceleration)
				if(speed<=turnspeed)    //change direction here
					dir=direction

			else if(dir==turn(direction,180))
				speed=max(0,speed-deacceleration)



