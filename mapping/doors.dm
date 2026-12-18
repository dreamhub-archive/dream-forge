map/building/door
	icon='doors.dmi'
	name="door"
	density=1
	layer=5
	icon_state="woodc"
	mouse_opacity=1
	var/locked=0
	var/lock
	var/admitdir
	var/owner
	New()
		..()
		lock="[lock] key"
	Initialize()
		..()

		//accessibleTurfs["f[GetFloor()]x[x]y[y]z[z]"]=lock
	proc/open(mob/O)
		var/opened=0
		if(!ismob(O)) return
		if(!O||!locked||O:dir==admitdir)
			if(copytext(icon_state,lentext(icon_state),lentext(icon_state)+1)=="c")
				opened=1
		else if(O)
			if(ckey(O.key)==ckey(owner))
				if(copytext(icon_state,lentext(icon_state),lentext(icon_state)+1)=="c")
					opened=1
			for(var/obj/o in O)
				if(o.tag==lock)
					if(copytext(icon_state,lentext(icon_state),lentext(icon_state)+1)=="c")
						O<<"You unlock the door with [lock]."
						icon_state="[copytext(icon_state,1,lentext(icon_state))]o"
						layer-=2
						density=0
						spawn(50)
							close()
					return
			if(!O.tmpmisc["lockmessage"])
				O<<"The door is locked and you don't have the key!"
			O.tmpmisc["lockmessage"] = 1
			spawn(20)
				if(O) O.tmpmisc["lockmessage"] = 0
		if(opened)
			icon_state="[copytext(icon_state,1,lentext(icon_state))]o"
			layer-=2
			density=0
			spawn(50)
				close()
			//if(istype(O,/NPC))
			//	O.Move(loc)

	proc/close()
		var/close=1
		for(var/atom/movable/m in loc)
			if(m:density&&abs(m:layer-layer)<2)
				close=0
		if(close&&copytext(icon_state,lentext(icon_state),lentext(icon_state)+1)=="o")
			icon_state="[copytext(icon_state,1,lentext(icon_state))]c"
			layer+=2
			density=1
		else if(copytext(icon_state,lentext(icon_state),lentext(icon_state)+1)=="o")
			spawn(50)
				close()
	Bumped(mob/O)
		open(O)
	sidel
		icon_state="woodlc"
		//New(){..();new /obj/shade/overwall(loc,layer-1.9,invisibility)}
	sider
		icon_state="woodrc"
		//New(){..();new /obj/shade/overwall(loc,layer-1.9,invisibility)}



