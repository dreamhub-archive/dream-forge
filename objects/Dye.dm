obj/G/dye
	// Just swap this for pri_clr
	icon='drinks.dmi'
	icon_state="vial"
	worth=5
	// Change to initialize?
	Read()
		..()
		Color(pri_clr)
	Write()
		..()
		//Color(pri_clr)
	New(loc,d,clr)
		pri_clr=clr
		if(!clr)
			pri_clr=pick("red","orange","purple","green","yellow","blue","white","black","gray")
		name="[pri_clr] dye"
		..()
		Color(pri_clr)
	MouseDrop(obj/over,sloc,oloc)
		if(istype(over,/obj/G/dye)&&ismob(loc)&&loc==over.loc&&loc==usr)
			var/c=pri_clr
			Mix(over.pri_clr)
			over:Mix(c)
		else if(istype(over,/obj/G)&&over:dyeable>0&&over.loc==loc&&ismob(loc))
			if(istype(over,/obj/G/container))
				var/choice=input("Would you like to dye this container or place the dye in it?","Dye [over.name]","Place") as null|anything in list("Dye","Place")
				if(choice=="Place")
					return ..()
				if(!choice)
					return
			var/list/choices=list()
			if(over.pri_clr!="none"&&(over:dyeable&1)==1)
				choices+="Primary Color"
			if(over.sec_clr!="none"&&(over:dyeable&2)==2)
				choices+="Secondary Color"
			if(over.ter_clr!="none"&&(over:dyeable&4)==4)
				choices+="Tertiary Color"
			if(choices.len==2)
				choices+="Both Colors"
			else if(choices.len>2)
				choices+="Primary & Secondary Colors"
				choices+="Primary & Tertiary Colors"
				choices+="Secondary & Tertiary Colors"
				choices+="All Colors"
			var/choice=input("Which part of the [over.name] do you wish to dye [pri_clr]?","Dye [over.name]") as null|anything in choices
			if(choice)
				var/flag=0
				switch(choice)
					if("Primary Color")
						flag|=1
					if("Secondary Color")
						flag|=2
					if("Tertiary Color")
						flag|=4
					if("Both Colors")
						if((over:dyeable&1)==1)
							flag|=1
						if((over:dyeable&2)==2)
							flag|=2
						if((over:dyeable&4)==4)
							flag|=4
					if("Primary & Secondary Colors")
						flag|=3
					if("Primary & Tertiary Colors")
						flag|=5
					if("Secondary & Tertiary Colors")
						flag|=6
					if("All Colors")
						flag|=7
				if((flag&1)==1)
					over.pri_clr=pri_clr
				if((flag&2)==2)
					over.sec_clr=pri_clr
				if((flag&4)==4)
					over.ter_clr=pri_clr
				loc=locate(1,1,1)
				over.ReSwapColors()
				usr.UpdateQuickslots(over)
				usr.UpdateInventory()
				del src
		..()
	proc/Mix(D)
		var/v=colors.Find(pri_clr)|colors.Find(D)
		// Replace orange
		if((v&192)==192)
			v&=~192
			v|=8
		// Replace purple
		if((v&320)==320)
			v-=320
			v|=16
		// Replace green
		if((v&384)==384)
			v-=384
			v|=32
		if(v==3) v=4
		if(colors[v]!=null)
			Color(colors[v])
		else
			return null
	proc/Color(c)
		pri_clr=c
		name="[pri_clr] dye"
		ReSwapColors()
		var/icon/I=icon(icon)
		I.Blend(icon(icon,"vialf"),ICON_OVERLAY)
		icon=I
