NPC/lamplighter
	job="lamplighter"
	var/tmp/lighttype=/obj/furniture/light/lamp/street_lamp
	var/tmp/obj/furniture/light/target
	var/tmp/list/schedule[]=list("lightstart"=10,"lightend"=14,"unlightstart"=1,"unlightend"=3)
	desc="lamplighter"
	equipment=list("1prirand"=/E/clothes/pants,\
		"2prirand"=/E/clothes/shirt,\
		"pribrown"=/E/footwear/boots/Leath,\
		"lantern"=/E/light/lantern)
	proc/FindTarget()
		var/min=100
		var/T
		for(var/obj/furniture/light/l in orange(src,min))
			if(l.z==z&&istype(l,lighttype)&&((l.on&&tmpmisc["onduty"]==2)||(!l.on&&tmpmisc["onduty"]==1)))
				if(get_dist(src,l)<min&&(!l.User||get_dist(src,l)<get_dist(src,l.User)))
					min=get_dist(src,l)
					T=l
		return T


	EventCycle(world_time)
		..()
		if(tmpmisc["onduty"]&&(!queue.len||(queue.len<=2&&target&&((tmpmisc["onduty"]==2&&!target.on)||(tmpmisc["onduty"]==1&&target.on)))))
			if(target)
				target.User=null
				target=null
			queue=new /list()
			target=FindTarget()
			if(target)
				target.User=src
				queue.Add(list("Move lamp"=target))
				queue.Add(list("Use lamp"=target))
			else
				tmpmisc["onduty"]=0

	PassiveCycle(world_time)
		if(TimeNum>=schedule["lightstart"]&&TimeNum<=schedule["lightend"])
			tmpmisc["onduty"]=1
			return 1
		else if(TimeNum>=schedule["unlightstart"]&&TimeNum<=schedule["unlightend"])
			tmpmisc["onduty"]=2
			return 1
		else if(tmpmisc["onduty"])//||(!tmpmisc["sitting"]&&!queue.len)) // This line will need to change once there are activities other than taverns
			//if(tmpmisc["onduty"]) world<<"Yay! Off duty lamplighter, [name]"
			// Getting off duty--find a tavern to hang out in
			tmpmisc["onduty"]=0
			/*var/list/choices=new /list()
			var/map/generator/G
			for(G in world)
				if(G.business&&findtext(G.business,"tavern"))
					choices+=G
			if(choices.len)
				G=pick(choices)
				var/obj/furniture/chair/C
				choices=new /list()
				for(C) // We need a way of detecting whether a chair is in a bedroom or not.
					if(C.z==G.z&&!C.seating)
						choices+=C
				if(choices.len)
					C=pick(choices)
					//world << "Holy shit! We found a chair in [G.name]"
					queue.Add(list("Move chair"=C))
					queue.Add(list("Sit"=C))*/
			return 1
		..()

