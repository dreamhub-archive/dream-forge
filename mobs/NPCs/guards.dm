NPC/guard
	New()
		..()
		tmpmisc["onduty"] = 1
	var/atom/destination
	var/atom/Perp
	var/mode
	EventCycle(world_time)
		..()
		if(!((world_time+stagger)%30))
			if(tmpmisc["onduty"]&&(!queue.len||(queue.len<=2&&!Perp)))
				FindTargets()

			//queue=new /list()
			//target=FindTarget()
	proc/FindTargets()
		for(var/mob/MM in (CrimeManager.GetCriminals(src,6)-enemies))
			if(MM.GetStatusEffect("Knocked Out"))
				Arrest(MM)
			else
				AddEnemy(MM)

	dialogue(mob/MM,msg,lang)
		if(!IsEnemy(MM))
			if(wordfinder(msg,"Greeting"))
				Say(pick("Move along, citizen."))
			if(wordfinder(msg,"Crime Report"))
				// This will all need to change to detect characters and actual crime accusations
				if(MM.crimes.len)
					Say(pick("Thank you for your assistance, [referPerson(MM)].",\
						"This information will be most helpful, [referPerson(MM)]."))
					for(var/vv in MM.crimes.len)
						CrimeManager.Report(vv,MM,)
					var/amnt = MM.crimes.len*5
					Emote("hands %name [amnt] Torin\s.",MM)
					var/obj/G/gold/gg = new(src)
					gg.amount = amnt
					gg.Update_Suffix()
					gg.Move(MM,src,1,amnt)
					MM.crimes = new /list()
				else
					Say(pick("Come back when you have new information, [referPerson(MM)].",\
						"Tell me something I don't know, [referPerson(MM)]."))
	WitnessCrime(crimenum,offender)
		phrase("Crime Report",offender,1,1)
		CrimeManager.Report(crimenum,src,offender)
		AddEnemy(offender)


	AcceptYield(mob/MM)
		if(istype(src,/NPC))
			Disengage(MM)
			if(MM in realview(8,src))
				Arrest(MM)

	proc/Arrest(mob/MM)
		var/list/log = list()
		var/confiscatedvalue=0
		for(var/obj/G/gg in MM)
			if(gg.evidence)
				if(!(gg.evidence in log))
					log+=gg.evidence
					CrimeManager.RegisterCrime(gg.evidence,src)
				confiscatedvalue+=gg.worth/3 // technically should be * amount...
				del gg
		if(MM.client)
			MM.UpdateInventory()
			MM.UpdateEquipment()
		var/severity = CrimeManager.GetSeverity(MM)
		severity -= confiscatedvalue
		severity -= CrimeManager.Fine(MM,severity)*0.5
		severity = round(severity*100,600)
		if(severity>600)
			CrimeManager.Jail(MM,factiontag,severity)
		CrimeManager.RemoveAlert(MM)


