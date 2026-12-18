obj/plant
	var/tmp/list/products[]=list()
	var/tmp/bounty = 60
	Click()
		var/descriptor = "This is a barren specimen."
		if(bounty > 120)
			descriptor = "This is a magnificent specimen."
		else if(bounty > 100)
			descriptor = "This is a beautiful specimen."
		else if(bounty > 75)
			descriptor = "This is a lovely specimen."
		else if(bounty > 50)
			descriptor = "This is an average specimen."
		else if(bounty > 30)
			descriptor = "This is a weak specimen."
		else if(bounty > 15)
			descriptor = "This is a poor specimen."
		usr.HelpDisplay(name,"[desc ? "[desc]  ":  ""][descriptor]" )
	DblClick()
		if((src in range(1,usr))&&!usr.tmpmisc["harvesting"]) // [[Need a check for if another skillgame in progress
			if (bounty <= 40 - usr.getSkillLevel("Agriculture")*3)
				usr << "You fail to find anything of value."
			else
				usr<<"You begin searching [src] for anything of interest..."
				usr.tmpmisc["harvesting"] = src

	proc/Grow()
		if(bounty < 50)
			bounty+=15
			if(istype(src,/obj/plant/tree))
				src:UpdateFoliage()
