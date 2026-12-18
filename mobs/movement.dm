atom/movable/Bump(atom/O,process)
	if(GetFloor()==O.GetFloor()&&process) // Was an "||override)"
		O.Bumped(src)
atom/movable/proc/Leaving(O){return 1}
atom/movable/proc/Coming(O){return 1}
atom/proc/Bumped(O)
atom/movable/var/tmp/stairmove
atom/movable/var/tmp/lastlight=0
atom/movable/proc/CardinalDir()
	if(dir in list(5,6))
		dir=4
	else if(dir in list(9,10))
		dir=8
atom/movable/Move(NewLoc,Dir,skip,force)
	if(ismob(src)&&src:tmpmisc["stuck"]&&!force)
		return 0
	var/turf/T=loc
	var/steps=0
	var/obj/sitting=null
	if(!lastlight)
		lastlight=GetFloor()
	var/nfl=0
	//if(ismob(src))
	//	src:see_invisible-=invissettings["x[x]y[y]z[z]l[src:GetFloor()]"]
	if(!NewLoc)return 0
	if(ismob(src))
		steps=src:misc["stairs"]
		if(reflects["x[NewLoc:x]y[NewLoc:y]z[NewLoc:z]l[GetFloor()]"]!=reflects["x[x]y[y]z[z]l[GetFloor()]"])
			src:Reflection(reflects["x[NewLoc:x]y[NewLoc:y]z[NewLoc:z]l[GetFloor()]"])
		if(src:tmpmisc["sitting"])
			var/obj/c=src:tmpmisc["sitting"]
			sitting=c
			// Bit operations?
			if(Dir!=turn(c:dir,180))
				// Handle table "turning."
				for(var/obj/furniture/chair/f in c:loc)
					if(!f:seating&&f:dir==turn(Dir,180))
						if(f:Seat(src))
							return 1
				// Handle table "sliding."
				if(Dir in list(turn(dir,90),turn(dir,-90)))
					for(var/obj/furniture/table/t in get_step(src,Dir))
						for(var/obj/furniture/chair/f in t:loc)
							if(!f:seating&&f:dir==dir)
								if(f:Seat(src))
									return 1
				// Block movement away from table in weird directions.
				if(locate(/obj/furniture/table) in loc)
					return 0
			src:SwapContainer()
	if(!skip)
		if(ismob(src)&&src:focus)
			if(get_dist(src,src:focus:loc)<9)
				if(src:focus:loc:GetFloor()!=src:GetFloor())
					del src:focus
			else
				del src:focus
		var/dd=get_dir(src,NewLoc)
		if(Dir) dir=Dir
		else dir=dd
		for(var/map/building/stairs_enter/s in loc)
			if(GetFloor()==s.GetFloor())//abs(s:layer-layer)<2)
				s:Leaving(src,dd)
		for(var/map/building/stairs/M in loc)
			// if(ismob(src)&&src:misc["stairs"]==M.dir&&(M:floor1==GetFloor()||M:floor2==GetFloor()))
			if(ismob(src)&&(M:floor1==GetFloor()||M:floor2==GetFloor()))
				nfl=M:floor1
				var/result=M:Leaving(src,dd)
				if(!result)
					return 0
				else if(result==2)
					NewLoc=get_step(NewLoc,1)
				else if(result==3)
					NewLoc=get_step(NewLoc,2)
		for(var/map/building/stairs/M in NewLoc)
			// if(ismob(src)&&src:misc["stairs"]==M.dir&&(M:floor1==GetFloor()||M:floor2==GetFloor()))
			if(ismob(src)&&(M:floor1==GetFloor()||M:floor2==GetFloor()))
				var/result=M:Coming(src,dd)
				stairmove=1
				if(!result)
					stairmove=0
					return 0
				else if(result==2)
					NewLoc=get_step(NewLoc,1)
				else if(result==3)
					NewLoc=get_step(NewLoc,2)
				else if(result==4)
					stairmove=0
		for(var/map/natural/slope/M in loc)
			if(ismob(src)&&(M:floor1==GetFloor()||M:floor2==GetFloor()))
				var/result=M:Leaving(src,dd)
				if(!result)
					return 0
				else if(result!=dir)
					NewLoc=get_step(src,result)
		for(var/map/natural/slope/M in NewLoc)
			// if(ismob(src)&&src:misc["stairs"]==M.dir&&(M:floor1==GetFloor()||M:floor2==GetFloor()))
			if(ismob(src)&&(M:floor1==GetFloor()||M:floor2==GetFloor()))
				var/result=M:Coming(src,dd)
				if(!result)
					return 0
				else if(result!=dir)
					NewLoc=get_step(src,result)
				/*stairmove=1
				if(!result)
					stairmove=0
					return 0
				else if(result==2)
					NewLoc=get_step(NewLoc,1)
				else if(result==3)
					NewLoc=get_step(NewLoc,2)
				else if(result==4)
					stairmove=0*/
		for(var/map/building/stairs_enter/M in NewLoc)
			if(M:GetFloor()==GetFloor())
				M:Coming(src)
		..()
	else
		loc=NewLoc
	if(ismob(src))
		// Update reflection
		src:UpdateReflection()
		if(src:Reading&&!(src:Reading in src))
			src:Reading:Close(src)
		if(istype(src:container,/turf))
			src:SwapContainer()
		src:GroundCheck()
	if(ismob(src)&&loc!=T&&isturf(loc))
		// Update reflection
		//if(src:reflection)
		//	src:reflection.loc=loc
		//	src:reflection.dir=dir
		// Update equipped lights
		if(istype(src,/PC))
			src:incStamina(-round(max((10-src:getSkillLevel("ProwPhys")/2)+src:tmpmisc["AW"]*2,1)))
			//world<<"[src:GetStatusEffect("Mobile")];[src:GetStatusEffect("Mobile")<=1] incBalance [2+src:tmpmisc["AW"]] + [src:GetStatusEffect("Tipsy")]"
			if(src:GetStatusEffect("Mobile")>1)
				src:incBalance(1+src:tmpmisc["AW"])
			src:incBalance(src:GetStatusEffect("Tipsy"))
		if(!nfl)
			nfl=GetFloor()
		if(footmasks["[x],[y],[z],[GetFloor()]"]!=src:tmpmisc["footmask"])
			src:tmpmisc["footmask"]=footmasks["[x],[y],[z],[GetFloor()]"]
			src:icons["footmask"]=footmaskicons["[x],[y],[z],[GetFloor()]"]
			src:Adjust()
		var/ofl=lastlight
		lastlight=nfl
		for(var/E/light/l in src)
			if(l.equipped)
				DarkCircle(T,l.intensity,l.increment,ofl,l.sec_clr)
				if(!src:tmpmisc["swimming"])
					LightCircle(loc,l.intensity,l.increment,nfl,l.sec_clr)
				else
					l.Unequip(src)
		// Update list of enemies
		for(var/mob/MM in src:enemies)
			if(!(MM in orange(10,src)))
				src:RemEnemy(MM)
			else if(MM.GetFloor()!=GetFloor())
				src:ShowMarker(MM,"enemy")
		for(var/mob/MM in (orange(10,src)-src:enemies))
			if(GetFactionRelationByMobs(src,MM)<=-2)
				src:AddEnemy(MM)
		for(var/mob/MM in src:allies)
			if(!(MM in orange(10,src)))
				src:RemAlly(MM)
			else if(MM.GetFloor()!=GetFloor())
				src:ShowMarker(MM,"ally")
		for(var/mob/MM in (orange(10,src)-src:allies))
			if(GetFactionRelationByMobs(src,MM)>=2)
				src:AddAlly(MM)
		if(istype(src,/PC))
			if(src:tmpmisc["swimming"])
				if(!(world.time%10)&&world.time==src:tmpmisc["lastmove"]&&src:GetStatusEffect("Ragged")>0)
					src:incSkill("ProwAqua",5)
				src:tmpmisc["lastmove"]=world.time+4-round(((src:getSkillLevel("ProwAqua")-src:tmpmisc["AW"])+1)/3)+(rand(0,(8-src:getSkillLevel("ProwAqua")))?1:0)
				if(src:tmpmisc["lastmove"]<world.time+1)
					src:tmpmisc["lastmove"]=world.time+1
				if(istype(src,/PC))
					src:misc["distanceswum"]+=6
					if(src:misc["distanceswum"]>18228) // 18228
						setMedal("Major League Swimmer",,src)
			else
				if(!(world.time%10)&&world.time==src:tmpmisc["lastmove"]&&src:GetStatusEffect("Ragged")>0)
					src:incSkill("ProwPhys",5)
				src:tmpmisc["lastmove"]=world.time+3-round(((src:getSkillLevel("ProwPhys")-src:tmpmisc["AW"])+1)/3)+(rand(0,(8-src:getSkillLevel("ProwPhys")))?1:0)
				if(src:tmpmisc["lastmove"]<world.time+1)
					src:tmpmisc["lastmove"]=world.time+1
				if(istype(src,/PC))
					src:misc["distancerun"]+=6
					if(src:misc["distancerun"]>138435) // 138435
						setMedal("Marathon Runner",,src)
		src:OverlapCircle(T,loc,ofl,nfl)


	else if(ismob(src)&&loc==T) // Failed to move; at the same loc we were at.
		// Update reflection's direction and reset stairs.
		src:misc["stairs"]=steps
		if(src:tmpmisc["sitting"]&&sitting)
			dir=sitting.dir
			sitting:Seat(src)
		if(src:reflection)
			//src:reflection:dir = dir
			src:Reflection(reflects["x[x]y[y]z[z]l[GetFloor()]"])
	stairmove=0
turf
	Exit(O,dd=0)
		for(var/tmp/map/building/M in src)
			if(istype(M,/map/building/stairs))
				continue
			if(istype(M,/map/building/stairs_enter))
				continue
			else if(abs(M:layer-O:layer)<3)
				if(M:Leaving(O,dd)){continue}
				else{return 0}
		for(var/tmp/obj/furniture/M in src)
			if(abs(M:layer-O:layer)<3)
				if(M:Leaving(O,dd)){continue}
				else{return 0}
		for(var/tmp/obj/plant/M in src)
			if(abs(M:layer-O:layer)<3)
				if(M:Leaving(O,dd)){continue}
				else{return 0}
		return 1

	Enter(O)
		if(ismob(O))
			if(O:dir==9) O:dir=8
			else if(O:dir==5) O:dir=4
		if(ismob(O)&&O:cart&&O:cart:contents:len&&stores["x[x]y[y]z[z]l[O:GetFloor()]"]!=O:cart:store)
			O<<"You have stolen merchandise from [O:cart:store]."
			var/vv
			for(var/obj/G/o in O:cart)
				vv+=o:worth*2*((o.amount)?(o.amount):1)
			var/crimenum=CrimeManager.AddCrime(O,"shoplifting",O:cart:store,vv,world.time)
			for(var/obj/G/o in O:cart)
				o.evidence = crimenum
				if(istype(o,/E)&&o:equipped)
					o:Unequip(O)
					o.Move(O,O,o:amount)
					o:Equip(O)
				else
					o.Move(O,O,o:amount)
			//witness
			var/skillcheck = rand(0,O:getSkillLevel("Discretion")*30)
			for(var/mob/MM in realview(view,O))
				if(MM==O||MM.GetStatusEffect("Knocked Out")) continue
				var/numtobeat = 30-rand(MM.attribute["awareness"]-20,MM.attribute["awareness"]+20)
				if((vv-skillcheck)>numtobeat)
					// Failed to be discreet, MM witnesses
					MM<<"You have witnessed [O] shoplifting from [O:cart:store]."
					//if(rand(O.attribute["awareness"]-20,O.attribute["awareness"]+20)>numtobeat) O<<"You think you were spotted."
					MM.WitnessCrime(crimenum,O)
				else
					O:incSkill("Discretion",vv/(O:getSkillLevel("Discretion")+1))

			//O:crimes["shoplifting_[v]@[O:cart:store]"]
			del O:cart
			O:stuck=0
		var/bumped=0
		if(istype(src,/turf/map))
			if(density&&!O:stairmove&&abs(layer-O:layer)<4)
				O:Bump(src,1)
				bumped=1
		for(var/mob/M in src)
			if(M:density&&abs(M:layer-O:layer)<3)
				O:Bump(M,1)
				bumped=1
		for(var/obj/M in src)
			if(M:GetFloor()==O:GetFloor())
				if(istype(M,/map/building/stairs))
					continue
				else if(M:density&&!O:stairmove)
					O:Bump(M,1)
					bumped=1
				else if(istype(M,/obj/furniture)&&!M:Coming(O))
					O:Bump(M,1)
					bumped=1
				else if(istype(M,/map)&&M:stopdirs&&!M:Coming(O))
					O:Bump(M,1)
					bumped=1
				else if(istype(M,/obj/plant)&&!M:Coming(O))
					O:Bump(M,1)
					bumped=1
		if(bumped){return 0}
		return 1
	Entered(atom/O)
		if(ismob(O))

			// Swimming stuff
			// If there is a change in swimming
			if(swim["x[x]y[y]z[z]l[O:GetFloor()]"]!=O:tmpmisc["swimming"])
				var/swimvar=swim["x[x]y[y]z[z]l[O:GetFloor()]"]
				// If (not swimming) or wading
				if(!O:tmpmisc["swimming"]||findtext(O:tmpmisc["swimming"],"shallow"))
					// If not entering more shallow water or empty, then they must change to swimming
					if(swimvar&&!findtext(swimvar,"shallow"))
						del O:reflection
						O:pixel_y-=12
						//O:layer-=2.1
				else
					// Must be swimming, if transition is to (not swimming) or wading
					if(!swimvar||findtext(swimvar,"shallow"))
						// Change to non-swimming mode
						//O:layer+=2.1
						O:pixel_y+=12

				O:tmpmisc["swimming"]=swimvar
				O:Adjust()
		..()

	Exited(O)
		for(var/map/M in src)
			if(abs(M:layer-O:layer)<3)
				if(istype(M,/map/building/stairs))
					continue
				else
					M:Leaving(O)
		if(ismob(O))
			if(O:tmpmisc["sitting"])
				var/obj/o=O:tmpmisc["sitting"]
				o:seating=null
				O:tmpmisc["sitting"]=null
				O:pixel_x=0
				O:pixel_y=0
				O:density=1
				O:layer=round(O:layer)
				O:Adjust()
		..()

atom
	proc/setDir(atom/ref)
		if(isnum(ref))
			dir=ref
			return 1
		var/d=get_dir(src,ref)
		if(!(d in list(1,2,4,8)))
			if(ref.y>y&&abs(ref.x-x)<abs(ref.y-y))
				d=1
			else if(ref.y<y&&abs(ref.x-x)<abs(ref.y-y))
				d=2
			else if(ref.x>x)
				d=4
			else
				d=8
		if(dir!=d)
			dir=d
			return 1
		else
			dir=d
			return 0

mob/Bump(mob/O,process)
	if(istype(src,/NPC)&&ismob(O)&&!IsEnemy(O))
		// Swap locations if space is occupied and reverse move is legal; may need to change this once combat is implemented.
		var/turf/t=loc
		if(tmpmisc["sitting"])
			loc.Exited(src)
		//misc["nextmove"]=world.time+src:speed // This was tabbed in another one
		//loc=O.loc
		spawn() Move(O.loc,get_dir(src,O),1) // Use skip flag
		if(get_dir(O,t) in list(5,6)&&GetAccess(4,O.x,O.y,O.z,O.GetFloor(),"stairs"))
			spawn() O.Move(get_step(O,4))
		else if(get_dir(O,t) in list(9,10)&&GetAccess(8,O.x,O.y,O.z,O.GetFloor(),"stairs"))
			spawn() O.Move(get_step(O,8))
		else if(GetAccess(get_dir(O,t),O.x,O.y,O.z,O.GetFloor()))
			spawn() O.Move(get_step(O,get_dir(O,t)))
		//UpdateReflection()
		//O.UpdateReflection()
	..()

mob/proc/OverlapCircle(turf/firstloc,turf/secondloc,oldlayer,newlayer)
	if(firstloc&&(firstloc.z in exteriors))
		if(secondloc&&(secondloc.z in exteriors))
			// If both; find overlaps; only update what needs to be
			if(overlaplayers["[firstloc.x],[firstloc.y],[firstloc.z]"]&&oldlayer<=overlaplayers["[firstloc.x],[firstloc.y],[firstloc.z]"])
				overlapoccupied["[firstloc.x],[firstloc.y],[firstloc.z]"]-=100
				for(var/atom/AA in overlapobjects["[firstloc.x],[firstloc.y],[firstloc.z]"])
					AA:AlterOverhead()
			if(overlaplayers["[secondloc.x],[secondloc.y],[secondloc.z]"]&&newlayer<=overlaplayers["[secondloc.x],[secondloc.y],[secondloc.z]"])
				overlapoccupied["[secondloc.x],[secondloc.y],[secondloc.z]"]+=100
				for(var/atom/AA in overlapobjects["[secondloc.x],[secondloc.y],[secondloc.z]"])
					AA:AlterOverhead()
			var/list/circle1=range(1,firstloc)
			var/list/circle2=range(1,secondloc)
			for(var/turf/TT in circle1-circle2)
				// Old overlap; subtract
				if(overlaplayers["[TT.x],[TT.y],[TT.z]"]&&oldlayer<=overlaplayers["[TT.x],[TT.y],[TT.z]"])
					overlapoccupied["[TT.x],[TT.y],[TT.z]"]-=10
					for(var/atom/AA in overlapobjects["[TT.x],[TT.y],[TT.z]"])
						AA:AlterOverhead()

			for(var/turf/TT in circle2-circle1)
				// New overlap; add
				if(overlaplayers["[TT.x],[TT.y],[TT.z]"]&&newlayer<=overlaplayers["[TT.x],[TT.y],[TT.z]"])
					overlapoccupied["[TT.x],[TT.y],[TT.z]"]+=10
					for(var/atom/AA in overlapobjects["[TT.x],[TT.y],[TT.z]"])
						AA:AlterOverhead()
		else
			if(overlaplayers["[firstloc.x],[firstloc.y],[firstloc.z]"]&&oldlayer<=overlaplayers["[firstloc.x],[firstloc.y],[firstloc.z]"])
				overlapoccupied["[firstloc.x],[firstloc.y],[firstloc.z]"]-=100
				for(var/atom/AA in overlapobjects["[firstloc.x],[firstloc.y],[firstloc.z]"])
					AA:AlterOverhead()
			for(var/turf/TT in range(1,firstloc))
				// Old overlap; subtract
				if(overlaplayers["[TT.x],[TT.y],[TT.z]"]&&oldlayer<=overlaplayers["[TT.x],[TT.y],[TT.z]"])
					overlapoccupied["[TT.x],[TT.y],[TT.z]"]-=10
					for(var/atom/AA in overlapobjects["[TT.x],[TT.y],[TT.z]"])
						AA:AlterOverhead()
	else if(secondloc&&(secondloc.z in exteriors))
		if(overlaplayers["[secondloc.x],[secondloc.y],[secondloc.z]"]&&newlayer<=overlaplayers["[secondloc.x],[secondloc.y],[secondloc.z]"])
			overlapoccupied["[secondloc.x],[secondloc.y],[secondloc.z]"]+=100
			for(var/atom/AA in overlapobjects["[secondloc.x],[secondloc.y],[secondloc.z]"])
				AA:AlterOverhead()
		for(var/turf/TT in range(1,secondloc))
			if(overlaplayers["[TT.x],[TT.y],[TT.z]"]&&newlayer<=overlaplayers["[TT.x],[TT.y],[TT.z]"])
				overlapoccupied["[TT.x],[TT.y],[TT.z]"]+=10
				for(var/atom/AA in overlapobjects["[TT.x],[TT.y],[TT.z]"])
					AA:AlterOverhead()
	// Handle folliage here
	if(firstloc && secondloc)
		for(var/obj/plant/tree/TT in range(5,src))
			var/list/turfblock = block(locate(TT.x-round(TT.width/32,1),TT.y+1,TT.z),locate(TT.x+round(TT.width/32,1),TT.y+round(TT.leafend/32,1),TT.z))
			if((secondloc in turfblock) && !(firstloc in turfblock))
				TT.Defoliate()
			else if(!(secondloc in turfblock) && (firstloc in turfblock))
				TT.Foliate()
	else if(firstloc)
		for(var/obj/plant/tree/TT in range(5,src))
			var/list/turfblock = block(locate(TT.x-round(TT.width/32,1),TT.y+1,TT.z),locate(TT.x+round(TT.width/32,1),TT.y+round(TT.leafend/32,1),TT.z))
			if((firstloc in turfblock))
				TT.Foliate()
	else
		for(var/obj/plant/tree/TT in range(5,src))
			var/list/turfblock = block(locate(TT.x-round(TT.width/32,1),TT.y+1,TT.z),locate(TT.x+round(TT.width/32,1),TT.y+round(TT.leafend/32,1),TT.z))
			if((secondloc in turfblock))
				TT.Defoliate()

	/*if(firstloc && secondloc)
		for(var/obj/plant/tree/TT in (range(2,firstloc) - range(2,secondloc)))
			TT.Foliate()
		for(var/obj/plant/tree/TT in (range(2,secondloc) - range(2,firstloc)))
			TT.Defoliate()
	else if(firstloc)
		for(var/obj/plant/tree/TT in range(2,firstloc))
			TT.Foliate()
	else if(secondloc)
		for(var/obj/plant/tree/TT in range(2,secondloc))
			TT.Defoliate()*/



mob/MoveTest
	base_event_cycle = 0
	invisibility=101
	density=1
proc/MoveTest(turf/Loc,Floor,Dir)
	var/mob/MoveTest/MT=new(Loc)
	MT.layer=4+(Floor-1)*6
	var/turf/TT=get_step(Loc,Dir)
	if(!TT)
		return 0
	MT.Move(TT)
	var/retval=(MT.loc!=Loc)
	del MT
	return retval

mob/verb
	FaceNorth()
		set name = ".FaceNorth"
		if(stuck||tmpmisc["sitting"]) return 0
		dir = NORTH
		if(reflection)
			reflection.dir = NORTH
	FaceSouth()
		set name = ".FaceSouth"
		if(stuck||tmpmisc["sitting"]) return 0
		dir = SOUTH
		if(reflection)
			reflection.dir = SOUTH
	FaceEast()
		set name = ".FaceEast"
		if(stuck||tmpmisc["sitting"]) return 0
		dir = EAST
		if(reflection)
			reflection.dir = EAST
	FaceWest()
		set name = ".FaceWest"
		if(stuck||tmpmisc["sitting"]) return 0
		dir = WEST
		if(reflection)
			reflection.dir = WEST
