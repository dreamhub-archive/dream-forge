#define SPEED_FAST 2
#define SPEED_MEDIUM 4
#define SPEED_SLOW 6
NPC
	parent_type=/mob/Humanoid
	var/GP=10
	var/trader=0 //0 = no trade at all; 1 = trade (personal stuff), 2 = store (business inventory)
	var/list/treasure[]=list() //highly value--willing to trade more for these items
	var/list/value[]=list() //value average--willing to trade about the actual worth
	var/list/dislike[]=list() //hardly value--will trade less; this is default for NPCs
	var/list/refuse[]=list() //will refuse to pay for these objects; default for stores
	var/speed=SPEED_MEDIUM //tick lag between movements; lower is faster; preset values above
	var/tmp/stagger=0 // This is used internally for the event cycle
	var/tmp/HP=0 // This is a bonus or penalty to their automated health
	var/tmp/techniquetag="Untrained - Balanced;proficient"
	var/tmp/factiontag
	race="Human"
	subrace="Random"
	hairstyle=null
	New()
		..()
		while(initializing){sleep(20)}
		if(gender=="neuter"){if(prob(60)){gender="male"}else{gender="female"}}
		icon_state="[gender]"
		see_invisible=GetFloor()
		stagger=rand(0,9)
		if(z in exteriors)
			invisibility=1
		else
			invisibility=GetFloor()
		if(subrace=="Random")
			var/vv
			if(race!="Random")
				vv=pickweight(racialbuild&(races[race]+race))
			else
				vv=pickweight(racialbuild)
			if(vv in races)
				race=vv
				subrace=pick(races[vv])
			else
				subrace=vv

		var/def/race/o=locate(subrace)
		icon=o.icon
		race=o.parentrace
		if(!sec_clr) sec_clr=pick(o:eyecolors)
		if(!ter_clr) ter_clr=pick(o:haircolors)
		if(!hairstyle&&gender=="female")
			hairstyle=pick(o:femhairstyles)
		else if(!hairstyle) hairstyle=pick(o:hairstyles)
		SetRace(race,subrace)
		misc["languages"]+=o:languages
		value+=/obj/G/gold
		for(var/v in equipment)
			var/obj/O
			var/t=equipment["[v]"]
			if(findtext(v,"pri"))
				if(findtext(v,"sec"))
					O=new t(src,copytext(v,findtext(v,"pri")+3,findtext(v,"sec")),copytext(v,findtext(v,"sec")+3,findtext(v,"tri")),copytext(v,findtext(v,"tri")+3))
				else
					O=new t(src,copytext(v,findtext(v,"pri")+3))
			else
				O=new t(src)
			if(O&&istype(O,/E)) O:Equip(src)
			equipment-=v
		if(!equipment.len)
			var/E/clothes/shirt/s=new(src,pick("red","blue","green","brown","white","black"),pick("red","blue","green","brown","white","black"))
			s:Equip(src)
			var/E/clothes/pants/p=new(src,pick("red","blue","green","brown","white","black"))
			p:Equip(src)
			var/E/footwear/boots/Leath/b=new(src)
			b:Equip(src)
		Adjust()
		//skills["techniques"]+=locate("[o:technique]") // No idea what this was supposed to accomplish
		//technique=locate("[o:technique]")
		attribute=o:attribute
		if(building){var/obj/O=locate(building);building=O}
		if(name=="random")
			name=namegenerator()
		tag="NPC [name] [job]"
		if(!istype(GP,/obj/G/gold))
			var/obj/G/gold/g=new(src)
			g:amount=GP
			GP=g
		if(dir==10){spawn(){Move(get_step(src,8))}}
		else if(dir==5){spawn(){Move(get_step(src,4))}}
		else if(dir==6){spawn(){Move(get_step(src,2))}}
		else if(dir==9){spawn(){Move(get_step(src,1))}}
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
		if(job=="commoner") tmpmisc["onduty"]=0
		else tmpmisc["onduty"]=1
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



	var/list/rep[]=list()
	var/list/response[]=list()
	var/list/actions[]=list()
	var/list/queue[]=list()
	var/lastaction
	job="commoner"
	name="random"
	dir=2
	sec_clr=null
	ter_clr=null
	servant
		wench
			gender="female"
			job="wench"
			equipment=list("prigray"=/E/clothes/shirt,\
			"pribrown"=/E/clothes/pants,\
			"priwhite"=/E/clothes/apron,\
			"boots"=/E/footwear/boots/Leath)
	innkeeper
		GP=100
		job="innkeeper"
		actions=list("pay","trade")
		equipment=list("prigray"=/E/clothes/shirt,\
		"pribrown"=/E/clothes/pants,\
		"priwhite"=/E/clothes/apron,\
		"boots"=/E/footwear/boots/Leath)
	shopkeeper
		GP=1000
		job="shopkeeper"
		trader=2 //0 = no trade at all; 1 = trade (personal stuff), 2 = store (business inventory)
		New()
			..()
			tmpmisc["onduty"]=1
	shopkeeper/fishmonger
		GP=100
		job="fishmonger"
		value=list(/obj/G/raw/fish)




