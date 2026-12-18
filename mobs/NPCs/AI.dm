NPC
	EventCycle(world_time)
		if(GetStatusEffect("Knocked Out"))
			return 0
		if(world_time/600==round(world_time/600)&&(world_time/600)%10==stagger)
			//world << "[world_time]/600=[world_time/600]%10==[stagger]"
			if(PassiveCycle(world_time))
				return
		if(incombat)
			CombatCycle(world_time)
			return ..()
		if("Stop" in queue)
			queue=new /list()
		if(!misc["nextidle"]){misc["nextidle"]=100;misc["nextmove"]=world_time}
		if(!queue.len&&world_time<misc["nextidle"])
			return
		if(queue.len)
			var/atom/t=queue[1]
			if(findtext(t,"Move")&&world_time>misc["nextmove"])
				if(tmpmisc["sitting"])
					var/obj/O=tmpmisc["sitting"]
					Move(get_step(src,turn(O.dir,180)),turn(O.dir,180))
					misc["nextmove"]=world_time+speed
					return
				t=queue["[queue[1]]"]
				if(!t)
					queue.Cut(1,2)
					return
				misc["nextmove"]=world_time+speed
				var/done=0
				var/stepdist=1
				var/delt=0
				// Creating /map/ here seems dangerous; revise this later!
				if((ismob(t)&&t:tmpmisc["sitting"]&&!IsAccessible(t,t.GetFloor(),))||istype(t,/obj/furniture/chair))
					var/list/L[]=list()
					L+=turn(t.dir,180)
					var/D=get_dir(src,t)
					if(D in list(5,6))
						D=4
					else if(D in list(9,10))
						D=8
					L+=D
					for(var/ii in list(1,2,4,8))
						if(!(ii in L)) L+=ii
					for(var/v in L)
						var/map/V=new(get_step(t,v)) // This might cause problems for chairs against walls
						if(IsAccessible(V,t.GetFloor(),))
							V.layer=t.layer
							t=V
							delt=1
							break
				if(isturf(t)||istype(t,/map)||istype(t,/obj/furniture))
					stepdist=0
				done=StepTowards(t,stepdist,)
				if(delt)
					del t
				if(done!=0)
					dir=get_dir(src,queue["[queue[1]]"])
					if(loc==locate(misc["savex"],misc["savey"],misc["savez"]))
						dir=misc["dir"]
					queue.Cut(1,2)
			else if(findtext(t,"Use")&&world_time>misc["nextmove"])
				var/obj/furniture/o=queue["[queue[1]]"]
				if(o)
					o.User=null
					o.Use(src)
					misc["nextmove"]=world_time+speed
				queue.Cut(1,2)
			else if(findtext(t,"Turn")&&world_time>misc["nextmove"])
				dir=queue["[queue[1]]"]
				misc["nextmove"]=world_time+speed
				queue.Cut(1,2)

			if(findtext(t,"Sit")&&world_time>misc["nextmove"])
				t=queue["[queue[1]]"]
				if(t&&istype(t,/obj/furniture/chair)&&!t:seating&&get_dist(src,t)<=1)
					t:Seat(src)
				queue.Cut(1,2)
		..()

	// Return 1 if this should cancel the active cycle
	proc/PassiveCycle(world_time)
		..()
		var/map/generator/GG=locate(map)
		if((z in exteriors&&Lighting<4)||(GG&&GG.lighting<3))
			for(var/E/light/LL in src)
				if(!LL.equipped)
					LL.Equip(src)
		if(!queue.len&&!tmpmisc["sitting"]&&misc["nextmove"]<world_time+600)
			var/atom/AA=misc["saveobj"]
			if(AA&&loc!=AA&&loc!=AA.loc)
				queue.Add(list("Move [rand(1,1000)]"=AA))

		return 1


