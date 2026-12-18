var/global/list/status2path[]=list()
var/global/list/headingloc[]=list("health"=1,"stamina"=2,"composure"=3,"balance"=4,"stealth"=5)
var/global/list/headingxoffset[]=list("health"=2,"stamina"=6,"composure"=10,"balance"=14,"stealth"=18)
mob/var/tmp/list/statuses[]=list()

mob/proc/AddStatusEffect(Name,Time=0,Magnitude=0)
	if(!status2path[Name])
		return 0
	var/PP=text2path(status2path[Name])
	if(locate(PP) in statuses&&!Time)
		return 0
	var/def/status/SE=new PP()
	if(SE)
		// Remove status effects with the same parent type--cannot set loc until this has been done
		if(SE.parent)
			for(var/def/status/SO in statuses)
				if(SO.type==SE.type)
					if(Time)
						SO.UpdateTimer(Time)
					del SE
					return 0
				if(SO.parent==SE.parent)
					RemStatusEffect(SO.name)
		SE.SetOwner(src)
		SE.OnAdd(src,Time,Magnitude)
		// If mob is a PC, figure out where to place this on their HUD
		if(istype(src,/PC))
			if(!SE.main)
				SE.SetScreenLoc("[headingloc[SE.heading]]: \
				[headingxoffset[SE.heading]+(16*(tmpmisc["SH_[SE.heading]"]%2))],\
				17:[-3-16*(round(tmpmisc["SH_[SE.heading]"]/2)+1)]")
				tmpmisc["SH_[SE.heading]"]++
			else
				SE.SetScreenLoc("[headingloc[SE.heading]]:[headingxoffset[SE.heading]],17:-3")
		statuses+=SE
		if(istype(src,/PC))
			UpdateCombat(1)
		return 1
	return 0



/*	if(!SE) return 0
	var/def/status/stamina/SE2 = locate(SE.parent_type) in client.screen
	if(SE2)
		if(SE2.shared)
			client.screen-=SE2
		else // Need to adjust this stuff later.
			del SE2
	if(client)
		client.screen+=SE
*/
mob/proc/HasStatusEffect(Name)
	if(!Name) return 0
	var/def/status/SE=locate(text2path(status2path[Name])) in statuses
	if(SE)
		return 1
	else
		return 0

mob/proc/GetStatusEffect(Name)
	// If Name is supplied, get level from that family, relative to Name's level (beginning at 1=has Name)
	if(!Name) return 0
	var/tt=(text2path(status2path[Name]))
	if(!tt) return 0
	var/tmp/def/status/SN=new tt()
	var/def/status/SE=locate(SN.parent_type) in statuses
	if(SE)
		return SE.level-SN.level+1
	else
		return 0

mob/proc/RemStatusEffect(Name)
	var/def/status/SE=locate(text2path(status2path[Name])) in statuses
	if(SE)
		if(!SE.main)
			statuses-=SE
			ArrangeStatusEffects()
		del SE

mob/proc/ArrangeStatusEffects()
	for(var/vv in headingloc)
		tmpmisc["SH_[vv]"]=0
	for(var/def/status/SE in statuses)
		if(SE.heading&&!SE.main)
			SE.SetScreenLoc("[headingloc[SE.heading]]: \
			[headingxoffset[SE.heading]+(16*(tmpmisc["SH_[SE.heading]"]%2))],\
			17:[-3-16*(round(tmpmisc["SH_[SE.heading]"]/2)+1)]")
			tmpmisc["SH_[SE.heading]"]++

def/status
	parent_type=/obj
	layer=100.2
	var/tmp
		starttime=0
		timer=0
		main=0
		parent
		mob/owner
		heading="health"
		eventcycle=0
		magnitude=0
		level=0 // for comparison between related status effects
	New()
		..()
		if(!status2path["[name]"])
			status2path["[name]"]="[type]"
			del src

	proc/SetOwner(mob/MM)
		if(!MM)
		else if(ReqsMet(MM))
			owner=MM
		if(owner&&eventcycle)
			GameController.AddReceiver(src,2)
	Del()
		if(owner)
			OnRemoval(owner)
			owner.statuses-=src
			owner.ArrangeStatusEffects()
		..()
		del src
	proc/SetScreenLoc(LL)
		if(!owner) return 0
		if(owner.client)
			screen_loc=LL
			owner.client.screen+=src
	proc/OnAdd(mob/MM,Time,Magnitude)
		if(Magnitude) magnitude=Magnitude
		if(Time) UpdateTimer(Time)
	proc/OnRemoval(mob/MM)
	proc/UpdateTimer(Time)
		if(!timer)
			spawn(Time)
				TimedRemoval()
		timer = Time
		starttime = world.time
	proc/TimedRemoval()
		if(!owner) return 0
		if(world.time>=starttime+timer)
			owner.RemStatusEffect(name)
		else
			spawn(starttime+timer-world.time)
				TimedRemoval()

	proc/ReqsMet(mob/MM)
		return 1
	EventCycle(world_time)
		if(1 || !owner || !owner.map)
			return 0
		return 1
	health
		parent="health"
		heading="health"
		icon='health.dmi'
		main=1
		eventcycle=1
		EventCycle(world_time)
			//manage health and such based on status
			if(!(world_time%50)&&owner.map)
				if(owner.misc["stamina"]<owner.maxStamina())
					owner.incStamina(max(40-(owner.getAW()*5)-(owner.GetStatusEffect("Firm")*5),5))
				if(owner.GetStatusEffect("Knocked Out")==1&&owner.misc["stamina"]>owner.maxStamina()*0.75)
					owner.RemStatusEffect("Knocked Out")

			if(!(world_time%100)&&owner.map)
				// Shift composure and balance according to technique
				if(owner.technique)
					var/nn=owner.GetStatusEffect(owner.technique.composure)
					if(nn>1)
						owner.incComposure(-5)
					else if(nn<1)
						owner.incComposure(5)
					nn=owner.GetStatusEffect(owner.technique.balance)
					if(nn>1)
						owner.incBalance(5)
					else if(nn<1)
						owner.incBalance(-5)

			if(!(world_time%300)&&owner.map)
				if(owner.misc["intoxication"]>0)
					owner.decIntox(1*(1+0.1*owner.getSkillLevel("MithAlc")))
				if(owner.misc["health"]<owner.maxHealth())
					owner.incHealth(owner.GetStatusEffect("Collapsing"))

		Healthy
			icon_state="healthy"
		Scratched
			icon_state="scratched"
		Wounded
			icon_state="wounded"
		Bloody
			icon_state="bloody"
		Crippled
			icon_state="crippled"
		Dying
			icon_state="dying"
	stamina
		parent="stamina"
		heading="stamina"
		icon='stamina.dmi'
		main=1
		Fresh
			icon_state="fresh"
			level=6
		Ready
			icon_state="ready"
			level=5
		Winded
			icon_state="winded"
			level=4
		Tired
			icon_state="tired"
			level=3
		Ragged
			icon_state="ragged"
			level=2
		Collapsing
			icon_state="collapsing"
			level=1
	composure
		parent="composure"
		heading="composure"
		icon='composure.dmi'
		main=1
		Serene
			icon_state="serene"
			level=5
			OnAdd(mob/MM)
				..()
				MM.incDefense("Parry",50)
			OnRemoval(mob/MM)
				MM.incDefense("Parry",-50)
		Calm
			icon_state="calm"
			level=4
			OnAdd(mob/MM)
				..()
				MM.incDefense("Parry",30)
			OnRemoval(mob/MM)
				MM.incDefense("Parry",-30)
		Indifferent
			icon_state="indifferent"
			level=3
			OnAdd(mob/MM)
				..()
				MM.incDefense("Parry",15)
			OnRemoval(mob/MM)
				MM.incDefense("Parry",-15)
		Angered
			icon_state="angered"
			level=2
			OnAdd(mob/MM)
				..()
				MM.incDefense("Parry",5)
			OnRemoval(mob/MM)
				MM.incDefense("Parry",-5)
		Enraged
			icon_state="enraged"
			level=1
	balance
		parent="balance"
		heading="balance"
		icon='balance.dmi'
		main=1
		Planted
			icon_state="planted"
			level=5

		Firm
			icon_state="firm"
			level=4
			OnAdd(mob/MM)
				..()
				MM.incDefense("Dodge",20)
			OnRemoval(mob/MM)
				MM.incDefense("Dodge",-20)
		Stable
			icon_state="stable"
			level=3
			OnAdd(mob/MM)
				..()
				MM.incDefense("Dodge",40)
			OnRemoval(mob/MM)
				MM.incDefense("Dodge",-40)
		Mobile
			icon_state="mobile"
			level=2
			OnAdd(mob/MM)
				..()
				MM.incDefense("Dodge",60)
			OnRemoval(mob/MM)
				MM.incDefense("Dodge",-60)
		Off_Balance
			name="Off-Balance"
			icon_state="offbalance"
			level=1
			OnAdd(mob/MM)
				..()
				MM.incDefense("Dodge",30)
			OnRemoval(mob/MM)
				MM.incDefense("Dodge",-30)
	stealth
		parent="stealth"
		heading="stealth"
		icon='stealth.dmi'
		main=1
		Obvious
			icon_state="obvious"
			level=5
		Visible
			icon_state="visible"
			level=4
		Obscured
			icon_state="obscured"
			level=3
		Hidden
			icon_state="hidden"
			level=2
		Invisible
			icon_state="invisible"
			level=1

	intoxication
		parent="intoxication"
		heading="health"
		icon='intoxication.dmi'
		var/list/bonuses[]=list()
		OnAdd(mob/MM)
			..()
			if(!istype(MM,/mob/Humanoid)) return 0
			for(var/vv in bonuses)
				MM.tmpmisc["Pro_[vv]"]+=bonuses[vv]
			MM.UpdateStats()
		OnRemoval(mob/MM)
			if(!istype(MM,/mob/Humanoid)) return 0
			for(var/vv in bonuses)
				MM.tmpmisc["Pro_[vv]"]-=bonuses[vv]
		Sober
			icon_state=""
			OnAdd(mob/MM)
				..()
				MM.UpdateStats()
				spawn(1)
					del src
		Buzzed
			icon_state="Buzzed"
			bonuses=list("Personality"=5,"Creativity"=5)
			level=1
		Tipsy
			icon_state="Tipsy"
			bonuses=list("Personality"=5,"Creativity"=10,"Dexterity"=-5)
			level=2
		Drunk
			icon_state="Drunk"
			bonuses=list("Creativity"=5,"Constitution"=5,"Dexterity"=-5,"Intelligence"=-5,"Awareness"=-5)
			level=3
		Hammered
			icon_state="Hammered"
			bonuses=list("Constitution"=10,"Personality"=-5,"Dexterity"=-5,"Intelligence"=-5,"Awareness"=-10)
			level=4
		Plastered
			icon_state="Plastered"
			bonuses=list("Constitution"=10,"Personality"=-5,"Dexterity"=-10,"Intelligence"=-10,"Awareness"=-15)
			level=5
		Gone
			icon_state="Gone"
			bonuses=list("Personality"=-5,"Dexterity"=-15,"Intelligence"=-15,"Awareness"=-20)
			level=6

		Hungover
			icon_state="Hungover"
			parent=null
		Over_Confident
			name="Over-Confident"
			icon_state="Over-Confident"
			parent=null
		Deadened
			parent=null
			icon_state="Deadened"
	Out
		heading="stamina"
		icon='stamina.dmi'
		parent="out"
		OnAdd(mob/MM)
			..()
			if(MM.client&&MM.client.game)
				MM.client.game.GameEnd(MM.client.game.mode)
			MM.misc["stamina"]=0
			MM.incStamina(1)
			MM.AddStatusEffect("Prone")
			MM.crimes = new /list()
			MM.ClearQueue()

		OnRemoval(mob/MM)
			if(!MM) return
			MM.RemStatusEffect("Prone")
			realview(view,MM)<<"[MM] regains consciousness."
			if(!MM.client)
				var/E/ww = MM.tmpmisc["lastritem"]
				if(ww)
					ww.Equip()
				ww = MM.tmpmisc["lastlitem"]
				if(ww)
					ww.Equip()
		Knocked_Out
			icon_state="knocked out"
			level=1
		Dead
			icon='health.dmi'
			heading="health"
			icon_state="dead"
			level=2
			main=1
	ProneTree
		heading="balance"
		icon='balance.dmi'
		parent="prone"
		OnAdd(mob/MM)
			//MM.incStamina(1)
			..()
			if(MM.tmpmisc["sitting"])
				var/obj/furniture/chair/OO=MM.tmpmisc["sitting"]
				//MM.loc.Exited(MM)
				OO.Unseat(MM)
				for(var/vv in list(turn(MM.dir,180),turn(MM.dir,90),turn(MM.dir,-90),MM.dir))
					var/turf/TT=get_step(MM,vv)
					if(TT)
						if(IsAccessible(TT,MM.GetFloor(),))
							MM.Move(TT,dir,1)
							MM.SwapContainer(null)
			MM.density=0
			MM.pixel_y-=10
			if(istype(MM,/mob/Humanoid))
				MM.flipped=pick(-90,90)
				if(MM.client) MM.client.moved=0
				MM.layer=MM.layer-0.5
				MM.AdjustFlipped()
			MM.stuck++
		OnRemoval(mob/MM)
			if(istype(MM,/mob/Humanoid))
				MM.flipped=0
				MM.layer=MM.layer+0.5
				MM.Adjust()
			MM.density=1
			MM.stuck--
			MM.pixel_y+=10
		Prone
			icon_state="prone"
			level=1
	StunnedTree
		heading="balance"
		icon='balance.dmi'
		parent="stunned"
		OnAdd(mob/MM,time)
			..()
			MM.stuck++
			new /obj/fx/effect/stunned(MM.loc,2,MM.layer+1,MM.invisibility,time)
		OnRemoval(mob/MM)
			MM.stuck--
		Stunned
			icon_state="stunned"
			level=2
		Hesitant
			icon_state="hesitant"
			level=1

	Heroic
		heading="composure"
		icon='stances.dmi'
		icon_state="heroic status"
		parent="heroic"
		level=1





/* Misc:
Fresh
Ready?
Winded
Tired
Ragged
-Second Wind


_Drinking (under balance?)
Buzzed
Tipsy
Drunk
Hammered
Plastered
Gone
-Hungover
-Confident
-Deadened?Invincible?

_Balance
Rooted
Firm
Stable
Shaky
Off-balance
*/

