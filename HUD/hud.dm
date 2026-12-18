HUD/parent_type=/obj

proc/AddHUD(client/CC)
	for(var/HUD/base/b in world)
		CC.screen+=b
	for(var/vv=7 to 14)
		new /HUD/quickslot(CC,"[vv],1")
	new /HUD/meter/health(CC)
	new /HUD/meter/stamina(CC)
	new /HUD/meter/composure(CC)
	new /HUD/meter/balance(CC)
	new /HUD/meter/stealth(CC)
	CC.mob.LoadQuickslots()
HUD/var/client/owner
HUD/base
	layer=100
	New()
		..()
		screen_loc="[x],[y]"
	bottom
		icon='hudbottom.png'
		name=""
	top
		icon='hudtop.png'
		name=""
HUD/meter
	layer=100.1
	var/color_
	New(client/C)
		C:screen+=src
		Meter(C:mob)
	proc/Meter(mob/M)
	health
		Meter(mob/M)
			icon_state="[round((M:misc["health"]/(M:maxHealth()))*100,10)]"
		icon='health.dmi'
		screen_loc="1:2,17:-3"
	stamina
		Meter(mob/M)
			icon_state="[round((M:misc["stamina"]/(M:maxStamina()))*100,10)]"
		icon='stamina.dmi'
		screen_loc="2:6,17:-3"
	composure
		Meter(mob/M)
			icon_state="[round(M:misc["composure"],10)]"
		icon='composure.dmi'
		screen_loc="3:10,17:-3"
	balance
		Meter(mob/M)
			icon_state="[round(M:misc["balance"],10)]"
		icon='balance.dmi'
		screen_loc="4:14,17:-3"
	stealth
		Meter(mob/M)
			icon_state="[round(M:misc["balance"],10)]"
		icon='stealth.dmi'
		screen_loc="5:18,17:-3"
HUD
	dithercontroller
		var/tmp/client/Targ
		New(client/c)
			Targ=c
			c.screen+=src
			for(var/ii=1 to 17)
				for(var/jj=1 to 17)
					new /HUD/dither(c,ii,jj)
		proc/Update()
			for(var/HUD/dither/DD in Targ.screen)
				DD.Update()

	dither
		icon='shade.dmi'
		mouse_opacity=2
		name=""
		icon_state="13"
		//screen_loc="SOUTH,WEST to NORTH,EAST"
		var/tmp/mob/Targ
		New(client/c,ex,yi)
			c.screen+=src
			Targ=c.mob
			screen_loc="[ex],[yi]"
			Update()
		proc/Update()
			if(!Targ||!Targ.client){del src}
			if(Targ.client.settings["dither"]&&!(Targ.z in exteriors))
				icon_state="13"
				invisibility=Targ.see_invisible
				layer=Targ.layer-3
			else
				icon_state="none"
				//invisibility=101
				layer=Targ.layer-3





