client
	perspective=MOB_PERSPECTIVE|EDGE_PERSPECTIVE
	command_text="say "
	var/list/settings[]=list("reflections"=3,"screen"=8,"dither"=1,"sound"=3,"fx"=1)
	var/tmp/moved=0
	var/tmp/cursormode="Interaction" // Of "Interaction", "Combat", and "Information"
	Move(l,d)
		if(mob.GetStatusEffect("Knocked Out")) return 0
		if(mob.trade)
			if(istype(mob.trade,/obj/trade))
				return 0
			else
				del mob.trade
		if(mob.stuck)
			return 0
		else
			// Other movement effects could go here.
			moved=1
			..()
	DblClick(atom/object,location,control)
		if(usr.GetStatusEffect("Knocked Out")&&!(istype(object,/def/pane)))
			return 0
		if(istype(object,/HUD/dither)||istype(object,/HUD/background))
			var/X1=mob.x
			var/Y1=mob.y
			// Find starting co-ordinates.
			if(istype(object)&&object:screen_loc&&(object in screen))
				var/tmp/atom/VE=virtual_eye
				X1+=text2num(copytext(object:screen_loc,1,findtext(object:screen_loc,",")))-9-(mob.x-VE.x)
				Y1+=text2num(copytext(object:screen_loc,findtext(object:screen_loc,",")+1,0))-9-(mob.y-VE.y)
			for(var/mob/MM in range(0,locate(X1,Y1,mob.z)))
				if(MM.GetFloor()==mob.GetFloor())
					MM.DblClick()
					return
			for(var/mob/MM in range(1,locate(X1,Y1,mob.z)))
				if(MM.GetFloor()==mob.GetFloor())
					MM.DblClick()
					return
		else
			return ..()

	Click(atom/object,location,control)
		if(istype(object,/HUD/dither)||istype(object,/HUD/background))
			var/X1=mob.x
			var/Y1=mob.y
			// Find starting co-ordinates.
			if(istype(object)&&object:screen_loc&&(object in screen))
				var/tmp/atom/VE=virtual_eye
				X1+=text2num(copytext(object:screen_loc,1,findtext(object:screen_loc,",")))-9-(mob.x-VE.x)
				Y1+=text2num(copytext(object:screen_loc,findtext(object:screen_loc,",")+1,0))-9-(mob.y-VE.y)
			for(var/mob/MM in range(0,locate(X1,Y1,mob.z)))
				if(MM.GetFloor()==mob.GetFloor())
					MM.Click()
					return
			for(var/mob/MM in range(1,locate(X1,Y1,mob.z)))
				if(MM.GetFloor()==mob.GetFloor())
					MM.Click()
					return
		else
			return ..()

HUD/base
	cursor
		layer=100.1
		Click()
			if(usr.client)
				usr.client.cursormode=name
				usr.client.mouse_pointer_icon=icon
		icon_state="hud"
		mouse_opacity=2
		Interaction
			name="Interaction"
			icon='cursor.dmi'
		Combat
			Click()
				if(usr.misc["JailTime"]>0)
					return 0
				else
					return ..()
			name="Combat"
			icon='combatcursor.dmi'
			pixel_x=-2

		Information
			name="Information"
			icon='infocursor.dmi'
			pixel_x=-4
	combat_grid


client
	var/HUD/skillgame/handler/game
	proc/DirHandler(d)
		if(!mob) return 0
		if(titlescreen&&mob)
			mob.dir=d
			return 0
		if(game)
			d=game.PressDir(d)
		if(d&&world.time>=mob.tmpmisc["lastmove"])
			Move(get_step(mob,d),d)
	Northwest();Northeast();Southwest();Southeast()

	North() DirHandler(1)
	South() DirHandler(2)
	East() DirHandler(4)
	West() DirHandler(8)


