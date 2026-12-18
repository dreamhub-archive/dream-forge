
mob/proc/Swoosh(T,D,D2,delay,def/ability/AA,auto=0)
	var/n=1
	var/IS
	switch(T)
		if("swipe")
			n=2
			if(D in list(1,2,4,8))
				IS="swipec"
			else
				IS="swipe"
		if("swing")
			n=3
			if(D in list(1,2,4,8))
				IS="swingsc"
			else
				IS="swings"
		if("chop")
			n=1
			if(D in list(1,2,4,8))
				IS="chopc"
			else
				IS="chop"
		if("sweep")
			n=4
			if(D in list(1,2,4,8))
				IS="sweep"
			else
				IS="sweepc"
		if("thrust")
			n=1
			if(D in list(1,2,4,8))
				IS="thrustc"
			else
				IS="thrust"
	if(!iconlist["[D];[D2]"])
		var/icon/ii=new('attacks.dmi')
		var/angle=0
		if(D2)
			if(D in list(6,2))
				angle=90
			if(D in list(10,8))
				angle=180
			if(D in list(9,1))
				angle=270
			var/angle2=WEST
			if(D in list(1,2,4,8))
				angle2=NORTHWEST
			ii.Flip(angle2)
			ii.Turn(angle)
		else
			if(D in list(5,4))
				angle=90
			if(D in list(6,2))
				angle=180
			if(D in list(10,8))
				angle=270
			ii.Turn(angle)
		iconlist["[D];[D2]"]=ii
	var/icon/II=iconlist["[D];[D2]"]
	var/obj/fx/slash/FF=new()
	if(AA)
		for(var/vv=1 to n)
			spawn(2*(n-1)) AA.HitLoc(src,(D2?get_step(src,turn(D,45*(vv-1))):get_step(src,turn(D,-45*(vv-1)))),auto)
	FF.Flick(II,loc,"[IS]",layer+0.4,invisibility,2,delay)
	/*for(var/vv=1 to n)
		var/obj/fx/F=new()
		if(AA)
			spawn(2*(n-1)) AA.HitLoc(src,(D2?get_step(src,turn(D,45*(vv-1))):get_step(src,turn(D,-45*(vv-1)))))
		F.Flick(I,(D2?get_step(src,turn(D,45*(vv-1))):get_step(src,turn(D,-45*(vv-1)))),"[vv]",layer+0.4,invisibility,2,delay)
	*/

mob/proc/DisplayQueue(time)
	for(var/vv=1 to 5)
		var/HUD/queue/Q=locate("[ckey];[vv]")
		if(vv<=length(combatqueue)&&Q)
			if(vv==1&&time)
				Q.SetAction(combatqueue[vv][1],time)
			else
				Q.SetAction(combatqueue[vv][1])
		else if(Q)
			Q.ClearAction()
mob/proc/FlickQueue(time)
	var/HUD/cooldown/Q=locate("[ckey];cooldown")
	if(Q)
		if(combatqueue.len)
			Q.SetFlick(time)
		else // Do this to reset a shaded queue box
			Q.SetFlick(-1)

HUD/queue
	layer=100.5
	var/area/action
	var/number
	icon='queue.dmi'
	icon_state=""
	New(client/C,n)
		..()
		owner=C
		screen_loc="[15-n],2"
		C.screen+=src
		number=n
		tag="[C.ckey];[n]"

	Click()
		if(action)
			usr.Dequeue(number)

	proc
		SetAction(atom/AA)
			if(AA)
				action=AA
				//if(number>1)
				//	icon_state="base"
				underlays=null
				underlays+=icon('abilities.dmi',"base")
				underlays+=image(AA.icon,,AA.icon_state,layer)
				underlays+=icon('abilities.dmi',"frame")
				name=AA.name
			else
				icon_state=""
				action=null
				underlays=null
				name=null
		ClearAction()
			icon_state=""
			action=null
			underlays=null
			name=null

HUD/cooldown
	layer=100.6
	mouse_opacity=0
	icon='queue.dmi'
	icon_state=""
	proc/SetFlick(time)
		if(!time)
			icon_state="base"
		else
			icon_state=""
			spawn() flick("[time]",src)
	New(client/C)
		..()
		if(C)
			owner=C
			screen_loc="14,2"
			C.screen+=src
			tag="[C.ckey];cooldown"

		if(!iconlist["queue"])
			var/icon/FinalI=icon(icon)
			for(var/vv=1 to 30)
				var/icon/AnimationI=icon()
				for(var/frame=1 to vv)
					var/icon/FrameI=icon(icon,"base")
					FrameI.Shift(SOUTH,round((frame/vv)*32))
					AnimationI.Insert(FrameI,"[vv]",2,frame,0,2)
				FinalI.Insert(AnimationI,"[vv]")
			iconlist["queue"]=FinalI
		icon=iconlist["queue"]


obj/fx
	invisibility=101
	mouse_opacity=0
	proc/Flick(Icon,Loc,Icon_state,Layer,Invisibility,Direction,Delay)
		layer=Layer
		invisibility=Invisibility
		loc=Loc
		icon=Icon
		icon_state=Icon_state
		flick(icon_state,src)
		spawn(Delay) del src
	slash
		pixel_x=-32
		pixel_y=-32
	abilityflash
		icon='combatfx.dmi'
		Flick(icon/II,IS,Layer,Invisibility)
			if(!iconlist["abilityflash_[IS]"])
				var/icon/FinalI=icon()
				for(var/frame=1 to 6)
					var/icon/FrameI=icon(II,IS)
					FrameI.Shift(NORTH,1*frame)
					FrameI.Blend(rgb(0,0,0,40*frame),ICON_SUBTRACT)
					FinalI.Insert(FrameI,"[IS]",2,frame,0,4)
				iconlist["abilityflash_[IS]"]=FinalI
			icon=iconlist["abilityflash_[IS]"]
			layer=Layer
			invisibility=Invisibility
			icon_state=IS
			flick(icon_state,src)
			spawn(10) del src
	note
		icon='combatfx.dmi'
		//proc/SetFlick(time)
		//	spawn() flick("[time]",src)
		Flick(Icon_state,Layer,Invisibility)
			layer=Layer
			invisibility=Invisibility
			icon_state=Icon_state
			flick(icon_state,src)
			spawn(10) del src
		New()
			..()
			if(!iconlist["combatnote"])
				var/icon/FinalI=icon()
				for(var/vv in list("dodge","parry","block","hit"))
					var/icon/AnimationI=icon()
					for(var/frame=1 to 6)
						var/icon/FrameI=icon(icon,vv)
						FrameI.Shift(NORTH,2*frame)
						FrameI.Blend(rgb(0,0,0,40*frame),ICON_SUBTRACT)
						AnimationI.Insert(FrameI,"[vv]",2,frame,0,4)
					FinalI.Insert(AnimationI,"[vv]")
				iconlist["combatnote"]=FinalI
			icon=iconlist["combatnote"]
	effect
		icon='abilityfx.dmi'
		var/duration=5
		var/flick=0
		New(loc,dir,Layer,Invisibility,duration_override=0)
			..()
			layer=Layer
			invisibility=Invisibility
			if(flick)
				icon_state=""
				flick(initial(icon_state),src)
			if(duration_override>0)
				duration = duration_override
			spawn(duration)
				del src
		dust
			icon_state="dust"
		stunned
			icon_state="stunned"
			pixel_y=20




