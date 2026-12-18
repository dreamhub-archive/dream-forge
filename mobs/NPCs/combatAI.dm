#define AGGRESSIVE	3
#define DEFENSIVE	2
#define BALANCED	1
#define SCARED		0

// Tactics
#define ENGAGE	1
#define RUN		2
#define HOLD	3

#define TACTICALRANGE	7

mob/var/CombatType=BALANCED
mob/var/tmp/Tactic=ENGAGE
mob/var/tmp/mob/Target

mob/proc/CombatCycle(world_time)
	if(!misc["nextmove"]){misc["nextmove"]=world_time}
	if(world_time<misc["nextmove"])
		return
	// If there are any enemies within the tactical range, use tactical assessment
	// May need to issue a stop command to the queue
	Target=null
	if(enemies.len)
		if(!length(enemies&realview(1,src)))
			var/dist=5000
			for(var/mob/MM in enemies)
				var/distance=distance(src,MM)
				if(distance<dist)
					dist=distance
					Target=MM
	else
		incombat=0
	if(Target)
		if(tmpmisc["sitting"])
			var/obj/O=tmpmisc["sitting"]
			Move(get_step(src,turn(O.dir,180)),turn(O.dir,180))
			misc["nextmove"]=world_time+(getAW()+1)*2
			return
		else
			StepTowards(Target,1)
			misc["nextmove"]=world_time+(getAW()+2)*2

	var/mob/list/nn=(enemies&realview(TACTICALRANGE,src))
	if(nn.len)
		// Consider combat abilities:
		if(!combatqueue.len)
			var/list/finalenemies[]=(enemies&realview(TACTICALRANGE,src))
			for(var/def/ability/aa in abilities["particular_[technique.name]"]+abilities["refined_[technique.parent]"]+abilities["generalized"])
				if(aa.lastused+aa.cooldown<world_time&&aa.ReqsMet(src))
					if(aa.Consider(src,finalenemies))
						aa.Enqueue(src,dir,dir,1,1)
						misc["nextmove"]=world_time+(getAW()+1)*2
						return
	else if(enemies.len&&Target) // else if
		// Otherwise, move toward the next "closest" enemy, using pathfinding command
		StepTowards(Target,1)
		misc["nextmove"]=world_time+(getAW()+1)*2
	else
		incombat=0
mob/proc/AcceptYield(mob/MM)
	if(istype(src,/NPC))
		Disengage(MM)

PF/Tactical_Report
	var/tmp/list/conditions[]=list("enemies"=0,"healthratio"=0,"adjacentsquares"=0,"proximality"=0,"occupied"=0)
	var/tmp/score=0
	New(turf/TT,mob/MM)
		// Need to also consider allies
		var/freedirs=list(1,2,4,8)
		var/floor=MM.GetFloor()
		if(MM.loc!=TT&&!(GetAccess(get_dir(MM,TT),MM.x,MM.y,MM.z,floor,MM.misc["stairs"]))&&(!MM.misc["stairs"]||!(GetAccess(get_dir(MM,TT),MM.x,MM.y,MM.z,floor-1,MM.misc["stairs"]))))
			conditions["occupied"]=1
		else
			for(var/mob/mm in range(TACTICALRANGE,TT)-MM)
				if(mm.GetFloor()!=floor) continue
				if(MM.IsEnemy(mm))
					conditions["proximality"]+=(TACTICALRANGE-get_dist(TT,mm))
				if(get_dist(mm,TT)==1)
					freedirs-=get_dir(mm,TT)
					if(MM.IsEnemy(mm))
						conditions["enemies"]++
						conditions["healthratio"]+=mm.misc["health"]
				else if(get_dist(mm,TT)==0)
					conditions["occupied"]=0
			if(!conditions["occupied"])
				for(var/dd in freedirs)
					if(!(GetAccess(dd,TT.x,TT.y,TT.z,floor,MM.misc["stairs"])))
						freedirs-=dd
				if(MM.misc["health"])
					conditions["healthratio"]/=MM.misc["health"]
				conditions["adjacentsquares"]=length(freedirs)
			if(TT==MM.loc)
				conditions["samesquare"]=1
			if(swim["x[TT.x]y[TT.y]z[TT.z]l[floor]"]&&!findtext(swim["x[TT.x]y[TT.y]z[TT.z]l[floor]"],"shallow"))
				conditions["swimming"]=1
	proc
		Score(NPC/MM)
			score=0
			if(!MM.technique)
				return
			else
				if(conditions["samesquare"])
					score+=10
				if(conditions["swimming"])
					score-=200
				if(MM.tmpmisc["Dodge"]>0)
					score+=conditions["adjacentsquares"]*MM.tmpmisc["Dodge"]
				if(MM.Tactic==ENGAGE)
					score+=conditions["proximality"]*10
				else if(MM.Tactic==RUN)
					score-=conditions["proximality"]*10
				score-=conditions["healthratio"]
				if(conditions["occupied"])
					score-=100000
			return score
