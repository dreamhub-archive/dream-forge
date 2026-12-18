mob/animal
	New()
		..()
		while(initializing){sleep(20)}

		see_invisible=GetFloor()
		if(z in exteriors)
			invisibility=1
		else
			invisibility=GetFloor()

		//tag=name
		//skills["techniques"]+=locate("[o:technique]") // No idea what this was supposed to accomplish
		//technique=locate("[o:technique]")
		misc["dir"]=dir
		misc["savex"]=x
		misc["savey"]=y
		misc["savez"]=z
		spawn() loc.Entered(src)
		if(!misc["saveobj"])
			for(var/map/building/f in loc)
				if(f.GetFloor()==GetFloor())
					misc["saveobj"]=f
			if(!misc["saveobj"])
				misc["saveobj"]=loc
		SetMap()
		OverlapCircle(null,loc,0,GetFloor())
		SetupMarkers()
		// Configure vitals
		if(!("health" in misc)||misc["health"]>maxHealth())
			misc["health"]=maxHealth()
		if(!("stamina" in misc)||misc["stamina"]>maxStamina())
			misc["stamina"]=maxStamina()
		if(!("composure" in misc))
			misc["composure"]=50
		if(!("balance" in misc))
			misc["balance"]=50
		misc["health"]=HP
		LightInitialize()
		Adjust()
		spawn(1)
			technique=locate("skill_[techniquetag]")
			//var/def/faction/FF=locate("faction_[factiontag]")
			if(factiontag) factions+=factiontag
			UpdateCombatMultipliers()
			incSkill("[technique.name]",getSkillExperience(technique.suffix))
			for(var/vv in technique.skills["primary"])
				incSkill("[vv]",getSkillExperience(technique.suffix))
			for(var/vv in technique.skills["secondary"])
				incSkill("[vv]",getSkillExperience(technique.suffix)*0.75)
			for(var/vv in technique.skills["average"])
				incSkill("[vv]",getSkillExperience(technique.suffix)*0.5)
			for(var/mob/MM in (orange(10,src)-allies))
				if(GetFactionRelationByMobs(src,MM)>=2)
					AddAlly(MM)
			InitializeAbilities()

	xpcap=401

	var/tmp/HP=5
	var/tmp/techniquetag="Beast - Agile;proficient"
	var/tmp/factiontag="Wildlife"
	var/tmp/mode="shy"
	var/tmp/shadow_name = "shadow"


	EventCycle(world_time)
		if(GetStatusEffect("Knocked Out"))
			return 0
		if(!misc["nextmove"]){misc["nextmove"]=world_time}
		if(world_time<misc["nextmove"])
			return
		if(factiontag=="Wildlife")
			var/DD=GetRetreat(5)
			if(DD)
				Move(get_step(src,DD),0,)
			if(length(enemies&realview(5,src)))
				misc["nextmove"]=world_time+5
			else
				Move(get_step(src,pick(1,2,4,8)),0,)
				misc["nextmove"]=world_time+50
		if(incombat)
			CombatCycle(world_time)
			return ..()

	Adjust()
		icon=initial(icon)
		//Reflection(reflects["x[x]y[y]z[z]l[GetFloor()]"])
		overlays=null
		underlays=null
		//reflection.overlays=null
		//reflection.underlays=null
		//var/icon/swim
		appliedicons=new /list()
		if(!icon) return
		//else if(findtext(tmpmisc["swimming"],"shallow")){swim=new('swim.dmi',"shallow");swim=swapcolors(swim,"[copytext(tmpmisc["swimming"],findtext(tmpmisc["swimming"],":")+1)]")}

		//if(findtext(tmpmisc["swimming"],"shallow"))
		//	overlays+=image(swim,,,layer+0.4)
		//	underlays+=new /image/shadow('fx.dmi',,"shadow",,layer-0.5)
		//else
		//	underlays+=new /image/shadow('fx.dmi',,"shadow",,layer-0.5)
		if(!GetStatusEffect("Knocked Out")&&shadow_name) underlays+=new /image/shadow('fx.dmi',,shadow_name,,layer-0.5)

		//if(client&&client.titlescreen&&client.selectedchar==src)
		//	overlays+=/HUD/creation/selector
		//if(istype(src,/PC)&&client&&client.settings["dither"]){for(var/HUD/dithercontroller/d in client.screen){d.Update()}}
		var/image/marker/MM = markers["party"]
		if(MM&&MM.layer!=layer-1.5)
			AdjustMarkers()
		return

	rabbit
		icon='rabbit.dmi'
		icon_state="Rabbit"
		HP=5
	dog
		Darodinese_warhound
			icon='dog.dmi'
			factiontag="Tame"
			icon_state="dog"
			HP=40
			techniquetag="Beast - Dog;professional"

mob/proc/GetRetreat(foresight=7)
	var/best
	var/bestnum=0
	var/list/totals=list("1"=0,"2"=0,"4"=0,"8"=0)
	for(var/mob/MM in enemies&realview(foresight,src))
		for(var/vv in list(0,1,2,4,8))
			if(get_step(src,vv))
				totals["[vv]"]+=distance(get_step(src,vv),MM)
				if(totals["[vv]"]>bestnum)
					bestnum=totals["[vv]"]
					best=vv
	return best

mob/proc/OldGetRetreat(foresight=7)
	var/best
	var/bestnum=0
	var/list/totals=list("1"=0,"2"=0,"4"=0,"8"=0)
	for(var/mob/MM in enemies&realview(foresight,src))
		for(var/vv in list(1,2,4,8))
			if(get_step(src,vv))
				totals["[vv]"]+=distance(get_step(src,vv),MM)
				if(totals["[vv]"]>bestnum)
					bestnum=totals["[vv]"]
					best=vv
	return best
