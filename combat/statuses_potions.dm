def/status
	/*var/tmp
		starttime=0
		timer=0
		main=0
		parent
		mob/owner
		heading="health"
		eventcycle=0
		magnitude=0
		level=0 // for comparison between related status effects
		*/
	Regenerating
		heading="health"
		icon='health.dmi'
		icon_state="regenerating"
		parent="regenerating"
		OnAdd(mob/MM,Time,Magnitude)
			//world<<"Shit: [Time];[Magnitude];[MM]"
			if(Time) UpdateTimer(Time*10)
		EventCycle(world_time)
			if(..())
				if(owner.misc["health"]<owner.maxHealth())
					owner.incHealth(5)
	Healing
		heading="health"
		icon='health.dmi'
		icon_state="healing"
		parent="healing"
		magnitude=10
		OnAdd(mob/MM,Time,Magnitude)
			//world<<"Shit: [Time];[Magnitude];[MM]"
			if(Magnitude) magnitude=Magnitude*5
			if(Time) UpdateTimer(Time)
		EventCycle(world_time)
			if(..())
				if(owner.misc["health"]<owner.maxHealth())
					owner.incHealth(magnitude)
	Refreshed // short term stamina boost
		heading="stamina"
		icon='health.dmi'
		icon_state="unknown"
		parent="refreshed"
		OnAdd(mob/MM,Time,Magnitude)
			//world<<"Shit: [Time];[Magnitude];[MM]"
			if(Magnitude) magnitude=Magnitude
			if(Time) UpdateTimer(Time)
		EventCycle(world_time)
			if(..())
				if(owner.misc["stamina"]<owner.maxStamina())
					owner.incStamina(magnitude)
	Sobering
		heading="health"
		icon='health.dmi'
		icon_state="unknown"
		parent="sobering"
		EventCycle(world_time)
			if(..())
				owner.decIntox(1)
	Stimulated // inc awa, dex, cre
		heading="balance"
		icon='health.dmi'
		icon_state="unknown"
		parent="stimulated"
	Poisoned // ?
		heading="health"
		icon='health.dmi'
		icon_state="unknown"
		parent="poisoned"
	Drained // stamina penalty
		heading="stamina"
		icon='health.dmi'
		icon_state="unknown"
		parent="drained"
	Enfeebled // health penalty (Afflicted?)
		heading="health"
		icon='health.dmi'
		icon_state="unknown"
		parent="enfeebled"
	Numbed // pain resistance
		heading="health"
		icon='health.dmi'
		icon_state="unknown"
		parent="numbed"
	Confused // lower intelligence
		heading="composure"
		icon='health.dmi'
		icon_state="unknown"
		parent="confused"
	Soothed // increase serenity
		heading="composure"
		icon='health.dmi'
		icon_state="unknown"
		parent="soothed"
	Agitated // increase rage
		heading="composure"
		icon='health.dmi'
		icon_state="unknown"
		parent="agitated"
	Disoriented // reduce balance
		heading="balance"
		icon='health.dmi'
		icon_state="unknown"
		parent="disoriented"


