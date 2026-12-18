Q/manager
	var/list/Q/quest/QuestPool[] = list()
	proc/DrawQuest()
	proc/GenerateQuest(faction)
		var/Q/quest/newquest = new()
		AddQuest(newquest,faction)

	proc/AddQuest(Q/quest/newquest,faction)
		faction = (faction ? (faction) : "general")
		if(faction)
			if(!(faction in QuestPool))
				QuestPool["faction"] = new /list()
				QuestPool["faction"]+=newquest


Q/objective
	var/suffix =""
	proc/Give(mob/MM)
		UpdateSuffix()
	proc/Evaluate(mob/MM)
		UpdateSuffix()
		return 1
	proc/Remove(mob/MM)
	proc/UpdateSuffix()


	kill
		New(targettag)
			target = targettag
		var/target
		Give(mob/MM)
			var/mob/mm = locate(target)
			if(mm)
				mm.tmpmisc["killed"] = 0
				mm.tmpmisc["killable"] = 1
		Evaluate(mob/MM)
			var/mob/mm = locate(target)
			if(mm&&!mm.tmpmisc["killed"])
				return 0
			return 1
		Remove(mob/MM)
			var/mob/mm = locate(target)
			if(mm)
				mm.tmpmisc["killed"] = 0
				mm.tmpmisc["killable"] = 0
		UpdateSuffix()
			var/mob/mm = locate(target)
			if(mm&&!mm.tmpmisc["killed"])
				suffix = "[mm] is alive"
			else
				suffix = "Completed"


	killnum
	deliver
		var/item
		var/target
		New(itemtag,targettag)
			item = itemtag
			target = targettag
		Give(mob/MM)



Q/quest
	var/list/Q/objective/objectives[]=list()
	var/list/mob/questers[]=list()
	proc/Evaluate(mob/MM)
		for(var/Q/objective/OO in objectives)
			if(!OO.Evaluate(MM))
				return 0
		return 1

