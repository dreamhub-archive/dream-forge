mob/Humanoid
mob
	proc/Soundset()
		if(client)
			if(client.settings["sound"]==1)
				if(z in exteriors)
					src<<sound(weatherext,1,,7)
				else
					src<<sound(weatherint,1,,7)
			else
				src<<sound(,,,7)
	proc/Sound(ext,int,chan)
		if(client)
			if(client.settings["sound"]==1)
				if(z in exteriors)
					src<<sound(ext,,,chan)
				else
					src<<sound(int,,,chan)
	var/tmp/list/speech[]=list("action","time"=0,"speaking"="Common","volume"=8)
	var/list/misc[]=list("languages"=list(),"savex"=1,"savey"=1,"intoxication"=0)
	var/tmp/list/tmpmisc[]=list()
	var/tmp/list/equipment[]=list()
	var/tmp/list/icons[]=list()
	var/tmp/list/iconoffsets[]=list()
	var/list/attribute[]=list("strength"=40,"intelligence"=45,"constitution"=35,"awareness"=30,"creativity"=45,"dexterity"=35,"personality"=50,"luck"=40)
	var/list/power[]=list()
	var/list/factions[]=list() // Only store tags in here
	var/tmp/map
	var/tmp/atom/container
	var/tmp/area/area
	var/tmp/obj/skill/technique/technique
	var/tmp/image/focus
	var/tmp/icon/refl
	var/tmp/obj/cart
	var/tmp/list/crimes[]=list()
	var/tmp/list/witness[]=list()
	var/tmp/obj/account
	var/tmp/lasttrans=0
	var/status="creating character"
	var/race="Human"
	var/subrace="Orecrestian"
	var/tmp/armor=0
	var/tmp/xpcap=2501
	var/job="adventurer"
	see_invisible=1
	invisibility=1
	layer=4
	pixel_step_size=2
	//sight=SEE_TURFS // I'm not certain why this is here.
	verb/who()
		for(var/mob/m in world)
			if(m.key)
				if(m.client&&m.client.titlescreen)
					usr<<"Logging In (key: [m.key])"
				else
					usr<<"[m] (key: [m.key])"
	proc/SwapFocus(M)
		if(!focus){focus=new /image('fx.dmi',M,"focus",100);focus.mouse_opacity=0}
		if(M)
			focus:loc=M
			src<<focus
		else
			del focus
	proc/SwapContainer(M)
		if(container)
			if(M&&istype(container,/obj/G/container))
				container:Close()
			else if(M&&istype(container,/obj/furniture/container))
				container:searching=null
		container=M

		if(!container)
			GroundCheck()
		UpdateContainer()
		/*if(container&&client){var/o=locate(/HUD/container) in client:screen;\
		if(!istype(container,/obj/furniture/table)&&container:shop&&!cart&&container:owner&&container:owner!=src&&container:owner!=building&&!(container:owner in factions)){\
			new /HUD/trade/cart(client,container:owner)}\
		if(o&&client){o:Update()}o=locate(/HUD/inventory) in client:screen;\
		if(o){o:invisibility=0}}
		else if(client){if(cart&&!cart:contents:len){del cart}var/o=locate(/HUD/container) in client:screen;\
		if(o&&client){o:Update()}o=locate(/HUD/inventory) in client:screen;\
		if(o){o:invisibility=101}}*/
	proc/GroundCheck()
		if(!client) return
		for(var/obj/G/o in loc)
			if(!container&&o.GetFloor()==GetFloor())
				SwapContainer(loc)
				return
	proc/SetMap()
		for(var/map/generator/g)
			if(g.z==z)
				map=g.tag
		Adjust()
		//t:EnteredLight(M)
		Soundset()
		UpdateWeather()
		if(client)
			if(z in exteriors)
				client:perspective=MOB_PERSPECTIVE|EDGE_PERSPECTIVE
			else
				client:perspective=MOB_PERSPECTIVE
			client.eye=src
//	Del()
//		..()
