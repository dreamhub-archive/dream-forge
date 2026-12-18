var/global/list/combatbits[]=list("DualWeap","Bladed","Cleaving","Blunt","Pole","Thrown","Exotic","Bow","LightWeap","MedWeap",\
				"HeavyWeap","Unarmed","LightArm","MedArm","HeavyArm","Unarmored")
var/global/list/WeightToNum=list("Unarmored"=0,"LightArm"=1,"MedArm"=2,"HeavyArm"=3)
var/global/list/NumToWeight=list("0"="Unarmored","1"="LightArm","2"="MedArm","3"="HeavyArm")
var/global/list/NumToFullWeight=list("0"="Unarmored","1"="Light Armor","2"="Medium Armor","3"="Heavy Armor")

client
	MouseDrop(atom/src_object,atom/over_object,atom/src_loc,atom/over_loc,src_control,over_control,params)
		//world << "drag:[src_object.type]--[src_object:screen_loc];[over_object.type]--[over_object.tag];[src_object:screen_loc];[params]"
		if(titlescreen||!ismob(mob)) return 0
		if(mob.GetStatusEffect("Knocked Out")) return 0
		if(cursormode=="Combat")
			if(src_control!="D_map.map"||over_control!="D_map.map")
				return ..()
			var/X1=mob.x
			var/Y1=mob.y
			var/X2=mob.x
			var/Y2=mob.y
			// Find starting co-ordinates.
			if(isobj(src_object)&&src_object:screen_loc)
				var/tmp/atom/VE=virtual_eye
				X1=text2num(copytext(src_object:screen_loc,1,findtext(src_object:screen_loc,",")))-9-(mob.x-VE.x)
				Y1=text2num(copytext(src_object:screen_loc,findtext(src_object:screen_loc,",")+1,0))-9-(mob.y-VE.y)
			else if(src_object)
				X1=src_object.x-mob.x
				Y1=src_object.y-mob.y
			// Find end co-ordinates.
			if(isobj(over_object)&&over_object:screen_loc)
				var/tmp/atom/VE=virtual_eye
				X2=text2num(copytext(over_object:screen_loc,1,findtext(over_object:screen_loc,",")))-9-(mob.x-VE.x)
				Y2=text2num(copytext(over_object:screen_loc,findtext(over_object:screen_loc,",")+1,0))-9-(mob.y-VE.y)
			else if(over_object)
				X2=over_object.x-mob.x
				Y2=over_object.y-mob.y

			// Find directions and crap.
			var/startdir=0
			var/startrange=1
			var/enddir=0
			var/endrange=1
			var/turf/T=locate(mob.x+X1,mob.y+Y1,mob.z)
			if(T!=mob.loc)
				startdir=get_dir(mob,T)
				if(T in range(src,1))
					startrange=2
				else
					startrange=0
			T=locate(mob.x+X2,mob.y+Y2,mob.z)
			if(T!=mob.loc)
				enddir=get_dir(mob,T)
				if(T in range(src,1))
					endrange=2
				else
					endrange=0

			var/angle=Angle(startdir,enddir)

			var/def/ability/Ability

			Ability=locate("ability_[startrange];[endrange];[angle]")
			if(Ability)
				//world<<"Ability: [Ability];[startdir]"
				if(!startdir||Ability.angle==16) startdir=enddir
				Ability.Enqueue(mob,startdir,enddir)
		..()

mob/proc/ArmorCalc()
	var/level=5
	var/total=0
	var/coverage=0
	incDefense("Dodge",tmpmisc["AW"]*10)
	for(var/E/vv in src)
		if(vv.equipped)
			if(vv.wt in (WeightToNum-"Unarmored"))
				level+=WeightToNum[vv.wt]*(vv.wornon.len+vv.speed)
				total+=vv.GetStrength()*(vv.wornon.len+vv.speed)
				coverage+=(vv.wornon.len+vv.speed)
	// These two things need to be affected by skills
	tmpmisc["AW"] = min(round(level/12),3) // Armor weight
	total+=getSkillLevel(NumToWeight["[tmpmisc["AW"]]"],1)
	tmpmisc["AC"] = (total/10)  //
	coverage+=(getSkillLevel(NumToWeight["[tmpmisc["AW"]]"],1)/2)
	tmpmisc["AP"] = (coverage/max(coverage+1,18+(getSkillLevel(NumToWeight["[tmpmisc["AW"]]"],1)/3)))*100
	incDefense("Dodge",-tmpmisc["AW"]*10)
	UpdateCombat(1)

mob/proc/getAC()
	if(!("AC" in tmpmisc))
		ArmorCalc()
	return tmpmisc["AC"]
mob/proc/getAW()
	if(!("AW" in tmpmisc))
		ArmorCalc()
	return tmpmisc["AW"]

mob/var/tmp/list/abilities[]=list()
mob/var/tmp/damage=1
mob/var/tmp/damagevar=3
mob/var/tmp/attackspeed=0
mob/var/tmp/weapons=0
mob/var/tmp/list/damagetypes[]=list()
mob/var/tmp/shields=0


mob/Click()
	..()
	if(!usr.client||usr.client.changing){return 0}
	if(usr.client.titlescreen&&usr.client.selectedchar!=src)
		if(usr.client.key!=tmpmisc["owner"]) return 0
		if(usr.client.selectedchar)
			usr.client.selectedchar.overlays-=/HUD/creation/selector
		usr.overlays-=/HUD/creation/selector
		overlays+=/HUD/creation/selector
		usr.client.selectedchar=src
		if(usr.client.titlescreen==-1)
			usr.client.titlescreen=2
			winset(usr, "creationwindow", "is-visible=false")
			usr:EndCreation()
			usr.SaveChar()
		key=usr.client.key
		UpdateStats()
		UpdateSkills()
		UpdateEquipment()
		UpdateInventory()
	else if(src!=usr)
		usr:SwapFocus(src)
		usr:speech["action"]=null
	else if(!(src in usr:client:screen))
		usr:speech["action"]=null
		del focus

mob/proc/incDefense(vv,amnt)
	if(!(vv in list("Block","Parry","Dodge")))
		return 0
	tmpmisc[vv]+=amnt
	if(vv=="Dodge")
		RemCombatSkill(vv)
		//world<<"[src] Holy shit [tmpmisc[vv]];[amnt]!"
		if(tmpmisc[vv]>0)
			AddCombatSkill(vv)
	else if(vv=="Block")
		RemCombatSkill(vv)
		if(shields&&tmpmisc[vv]>0)
			AddCombatSkill(vv)
	else if(vv=="Parry")
		RemCombatSkill(vv)
		RemCombatSkill("DualWeap")
		RemCombatSkill("Unarmed")
		if(weapons&&tmpmisc[vv]>0)
			AddCombatSkill(vv)
		if(!weapons)
			AddCombatSkill("Unarmed")
		else if(weapons==2)
			AddCombatSkill("DualWeap")



mob/DblClick()
	..()
	if(usr.client&&usr.client.cursormode=="Combat")
		if(usr!=src)
			if(!usr.IsEnemy(src)&&!GetStatusEffect("Knocked Out")&&!usr.IsAlly(src)&&!usr.IsParty(src))
				var/override = (ExistsAtFloor(/map/building/practice_area, loc, GetFloor()) && ExistsAtFloor(/map/building/practice_area, usr.loc, usr.GetFloor()))
				if(override)
					if(!(usr in sparrers)) sparrers.Add(usr)
					if(!(src in sparrers)) sparrers.Add(src)
				usr.Assault(src, override)
				usr.AddEnemy(src, override)


mob/proc
	InitializeAbilities()
		abilities["generalized"]=new /list()
		abilities["all"]=new /list()
		var/def/ability/General/Yield/AC = new()
		abilities["generalized"]+=AC
		abilities["all"]+=AC
		for(var/vv in skills)
			var/obj/skill/technique/SS=locate("skill_[vv];[getSkillTitle(vv)]")
			if(istype(SS,/obj/skill/technique))
				var/lvl = getSkillLevel(vv)
				if(lvl>0)//&&getSkillTitle(s.icon_state)==s.suffix)
					// Add abilities for this skill rank
					abilities["particular_[vv]"]=list()
					if(!("refined_[SS.parent]" in abilities))
						abilities["refined_[SS.parent]"]=list()
					for(var/ii=1 to lvl)
						if(("[ii]" in SS.abilities)&&length(SS.abilities["[ii]"])>0)
							if(lvl-ii>=4) // At 4 levels over, become generalized
								for(var/ab in SS.abilities["[ii]"])
									var/def/ability/AB=(locate(ab) in abilities["all"])
									if(!AB)
										AB=new ab()
										abilities["all"]+=AB
									if(client) client.screen+=AB
									if(!(AB in abilities["generalized"]))
										abilities["generalized"]+=AB
							else if(lvl-ii>=2) // At 2 levels over, become refined
								for(var/ab in SS.abilities["[ii]"])
									var/def/ability/AB=(locate(ab) in abilities["all"])
									if(!AB)
										AB=new ab()
										abilities["all"]+=AB
									if(client) client.screen+=AB
									if(!(AB in abilities["refined_[SS.parent]"]))
										abilities["refined_[SS.parent]"]+=AB
							else
								for(var/ab in SS.abilities["[ii]"])
									var/def/ability/AB=(locate(ab) in abilities["all"])
									if(!AB)
										AB=new ab()
										abilities["all"]+=AB
									if(client) client.screen+=AB
									abilities["particular_[vv]"]+=AB


	SwapTech(vv)
		if(vv)
			technique=locate("skill_[vv];[getSkillTitle(vv)]")
		UpdateCombatMultipliers()
		UpdateCombat(1)

	UpdateCombatMultipliers()
		var/avg=0
		var/count=0
		var/multavg=0
		var/multcount=0
		if(!technique) return 0
		var/obj/skill/technique/TT=locate("skill_[technique.name];beginner")
		tmpmisc["combatskills"] = new /list()

		for(var/vv in tmpmisc["combatskillsinuse"])
			avg+=(getSkillLevel(vv,1)+1)
			count++
		if(!count)
			avg=1
		else
			avg=avg/count
		for(var/vv in tmpmisc["combatskillsinuse"])
			tmpmisc["combatskills"][vv]=avg/(getSkillLevel(vv)+1)
			if(vv in TT.skills["primary"])
				tmpmisc["combatskills"][vv]*=1
				multavg+=1
			else if(vv in TT.skills["secondary"])
				tmpmisc["combatskills"][vv]*=0.5
				multavg+=0.5
			else if(vv in TT.skills["average"])
				tmpmisc["combatskills"][vv]*=0.25
				multavg+=0.25
			else
				tmpmisc["combatskills"][vv]*=0.1
				multavg+=0.1
			multcount++
		if(!multcount)
			multavg=1
		else
			multavg=multavg/multcount
			tmpmisc["combatskills"]["technique"]=multavg
		//UpdateCombat()

	AddCombatSkill(NN)
		if(!tmpmisc["combatskillsinuse"])
			tmpmisc["combatskillsinuse"] = new /list()
		if(locate("skill_[NN];beginner"))
			tmpmisc["combatskillsinuse"]+=NN
		UpdateCombatMultipliers()
	RemCombatSkill(NN)
		if(!tmpmisc["combatskillsinuse"])
			tmpmisc["combatskillsinuse"] = new /list()
		if(locate("skill_[NN];beginner"))
			tmpmisc["combatskillsinuse"]-=NN
		UpdateCombatMultipliers()

	TakeDamage(amnt, mob/Hitby)
		if(!GetStatusEffect("Knocked Out"))
			incHealth(-amnt)
			if(misc["health"]<=0)
				Death(Hitby)
			else
				for(var/def/ability/AB in tmpmisc["abilitiesinuse"])
					if(AB.duration>0)
						AB.OnHit(src,Hitby)

	Death(mob/Killer)
		if(GetStatusEffect("Knocked Out")) return 0
		if(!istype(src,/mob/Humanoid)&&!istype(src,/mob/dummy))
			realview(view,Killer)+realview(view,src)<<"[Killer] killed [src]."
			icon_state="[icon_state]d"
			AddStatusEffect("Dead")
			for(var/mob/MM in enemies) // Change this after we're storing
				RemEnemy(MM)
			Disarm()
			Adjust()
		else if(istype(src,/mob/Humanoid))
			realview(view,Killer)+realview(view,src)<<"[Killer] knock\s out [src]."
			if(Killer.tmpmisc["started it with [tag]"] && !(Killer in sparrers) && !(src in sparrers))
				var/crimenum=CrimeManager.AddCrime(Killer,"attempted murder",tag,200,world.time)
				Killer<<"You have attempted to murder [src]."
				for(var/mob/MM in realview(view,Killer))
					if(MM!=Killer&&!MM.GetStatusEffect("Knocked Out"))
						MM.crimes.Add(crimenum)
						MM<<"You have witnessed [Killer] attempting to murder [src]!"
						if(istype(MM,/NPC))
							MM.WitnessCrime(crimenum,Killer)
				Killer.tmpmisc.Remove("started it with [tag]")
			AddStatusEffect("Knocked Out")
			for(var/mob/MM in enemies) // Change this after we're storing
				RemEnemy(MM)
			Disarm()
	Disarm()
		var/E/WW=equipment["ritem"]
		tmpmisc["lastritem"] = WW
		if(WW)
			WW.Unequip(src)
		WW=equipment["litem"]
		tmpmisc["lastlitem"] = WW
		if(WW)
			WW.Unequip(src)


	Assault(mob/MM, override = 0)
		if(MM&&!MM.IsEnemy(src)&&(istype(MM,/PC)||istype(MM,/NPC))&&!override)
			AddEnemy(MM)
			tmpmisc["started it with [MM.tag]"]=1
			src<<"You have committed assault against [MM]!"
			MM<<"[src] has assaulted you!"
			var/crimenum=CrimeManager.AddCrime(src,"assault",MM.tag,50,world.time)
			for(var/mob/NN in realview(view,src))
				if(NN!=src&&!NN.GetStatusEffect("Knocked Out"))
					NN.crimes.Add(crimenum)
					if(NN!=MM)
						NN<<"You have witnessed [src] assault [MM]!"
					if(istype(NN,/NPC))
						NN.WitnessCrime(crimenum,src)

	ShareEnemies(mob/MM)
		if(!(src in sparrers) && !(MM in sparrers))
			for(var/mob/mm in enemies-MM.enemies)
				MM.AddEnemy(mm)
			for(var/mob/mm in MM.enemies-enemies)
				AddEnemy(mm)

	RemEnemy(mob/MM)
		tmpmisc.Remove("started it with [MM.tag]")
		if(MM in enemies)
			enemies-=MM
			RemMarker(MM,"enemy")
		if(MM.IsEnemy(src))
			MM.RemEnemy(src)

	AddEnemy(mob/MM,passed=0)
		if(MM.GetStatusEffect("Knocked Out")) return 0
		if(GetStatusEffect("Knocked Out")) return 0
		if(IsAlly(MM)||IsParty(MM)) return 0
		incombat=1
		if(!(MM in enemies))
			enemies+=MM
		ShowMarker(MM,"enemy")
		if(!MM.IsEnemy(src))
			MM.AddEnemy(src)
		if(!passed && !(MM in sparrers) && !(src in sparrers))
			for(var/mob/mm in allies)
				mm.AddEnemy(MM,1)
			if(party)
				for(var/mob/mm in party.members)
					mm.AddEnemy(MM,1)
	ClearEnemies()
		for(var/mob/MM in enemies)
			RemEnemy(MM)

	ClearSparEnemies()
		for(var/mob/MM in enemies)
			if(MM in sparrers)
				RemEnemy(MM)

	IsEnemy(mob/MM)
		// Need a better way of detecting this, for NPC vs NPC fights?
		return (MM in enemies)

	RemAlly(mob/MM)
		if(MM in allies)
			allies-=MM
			RemMarker(MM,"ally")
		if(MM.IsAlly(src))
			MM.RemAlly(src)

	AddAlly(mob/MM)
		if(!(MM in allies))
			allies+=MM
			ShareEnemies(MM)
			ShowMarker(MM,"ally")
		if(!MM.IsAlly(src))
			MM.AddAlly(src)
		if(MM in enemies)
			RemEnemy(MM)

	IsAlly(mob/MM)
		// Need a better way of detecting this, for NPC vs NPC fights?
		return (MM in allies)


	IsParty(mob/MM)
		// Need a better way of detecting this, for NPC vs NPC fights?
		if(party)
			return (MM in party.members)
		return 0

	/*CombatAI()
		if(combat&&get_dist(src,combat)<=1)
			return Attack(combat)*/

	// Combat Queue management
	Enqueue(list/L,ii, priority=1)
		if(!L||combatqueue.len>=QUEUEMAX) return
		L.Add(priority)
		if(priority&&combatqueue.len>0)
			var/list/LL=combatqueue[1]
			// If LL's priority is 0 (stored in the last index), replace that item
			if(LL[LL.len]==0)
				Dequeue(1)
				ii=1
		combatqueue.Insert(ii,list(L))
		//ComboFinder()
		DisplayQueue()
	Dequeue(ii=1,update=0)
		if(!ii||ii>combatqueue.len) return
		combatqueue.Cut(ii,ii+1)
		if(update)
			DisplayQueue()
	ClearQueue()
		while(combatqueue.len)
			Dequeue()
		DisplayQueue()

	Flick(IS)



proc/Angle(enddir,startdir,retactual=0)
	if(!enddir||!startdir) return 0
	var/angle=0
	if(enddir&&startdir)
		if(dirbits[startdir]>dirbits[enddir]) angle=dirbits[startdir]/dirbits[enddir]
		else angle=dirbits[enddir]/dirbits[startdir]
	if(angle==64) angle=4 // (16)
	else if(angle==128) angle=2 // (64)
	else if(angle==32) angle=8 // (4)
	return angle

proc/getStartFromAngle(enddir,angle,reverse=0)
	if(!enddir||!angle) return enddir
	return turn(enddir,angle*(reverse?-1:1))


proc/GetSpeedStrength(vv)
	if(vv>=8)
		return "Glacial"
	else if(vv>=7)
		return "Lethargic"
	else if(vv>=6)
		return "Slow"
	else if(vv>=5)
		return "Sluggish"
	else if(vv>=4)
		return "Typical"
	else if(vv>=3)
		return "Quick"
	else if(vv>=2)
		return "Fast"
	else if(vv>=1)
		return "Rapid"
	else
		return "Instantaneous"
// Instantaneous, Rapid, Fast, Quick, Typical, Sluggish, Slow, Lethargic, Glacial

proc/GetPowerStrength(var/vv)
	if(vv>=12)
		return "Incredible"
	else if(vv>=10)
		return "Amazing"
	else if(vv>=8)
		return "Excellent"
	else if(vv>=7)
		return "Great"
	else if(vv>=6)
		return "Good"
	else if(vv>=5)
		return "Above Average"
	else if(vv>=4)
		return "Average"
	else if(vv>=3)
		return "Below Average"
	else if(vv>=2)
		return "Poor"
	else if(vv>=1)
		return "Atrocious"
	else
		return "Negligible"
