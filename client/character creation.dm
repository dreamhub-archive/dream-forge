client/var/tmp/changing=0
client/var/tmp/points=3
client/var/tmp/obj/selected=null
client/var/tmp/list/pointsalloc[]=list()
PC/proc
	StartCreation()
		gender="neuter"
		client.points=3
		verbs+=typesof(/PC/creation/proc)
		SetGender((client.gender in list("male","female"))?(client.gender):("male"))
		SetRace("Human","Orecrestian",1)
		SetKit("Soldier")
		ownerkey=ckey
		Adjust()
		winset(src, "creationwindow", "is-visible=true")
		UpdateInventory()
		UpdateEquipment()
		UpdateStats()
		UpdateSkills()
		UpdatePalette()
		client.selectedchar=src
		client.selectedchar.overlays+=/HUD/creation/selector
		src<<output(name, "lblName")
		var/def/hair/H=GetHairStyle(src)
		if(H) src<<output(H.name,"lblHairStyleName")
		vers=SFVERS
	EndCreation()
		verbs-=typesof(/PC/creation/proc)
		if(client)
			client.changing=1
			client.titlescreen=2
			Adjust()
			winset(src, "creationwindow", "is-visible=false")
			UpdateInventory()
			UpdateEquipment()
			UpdateStats()
			UpdateSkills()
			UpdatePalette()
			misc["health"]=maxHealth()
			misc["stamina"]=maxStamina()
			misc["balance"]=50
			misc["composure"]=50
			status=""
			tag="[ckey];[name]"
			SaveChar()
			client.changing=0
PC/creation/proc
	SetName()
		name=input("What is your name?","Name Thyself",name) as text
		name=copytext(usr.name,1,37)
		src<<output(name, "lblName")
	RaceLeft()
		if(client.changing){return 0}
		client.changing=1
		var/num=races.Find(race)
		if(num==1){num=races.len+1}
		SetRace(races[--num],pick(races["[races[num]]"]),1)
		client.changing=0
	RaceRight()
		if(client.changing){return 0}
		client.changing=1
		var/num=races.Find(race)
		if(num+1>races.len){num=0}
		SetRace(races[++num],pick(races["[races[num]]"]),1)
		client.changing=0
	SubRaceLeft()
		if(client.changing){return 0}
		client.changing=1
		var/num=1
		var/list/l=races["[race]"]
		while(l[num]!=subrace){num+=1}
		if(num-1==0){num=l.len+1}
		SetRace(race,l[--num],1)
		client.changing=0
	SubRaceRight()
		if(client.changing){return 0}
		client.changing=1
		var/num=1
		var/list/l=races["[race]"]
		// Substitute finds for all of these whiles.
		while(l[num]!=subrace){num+=1}
		if(num+1>l.len){num=0}
		SetRace(race,l[++num],1)
		client.changing=0
	SetMale()
		SetGender("male")
	SetFemale()
		SetGender("female")
	KitLeft()
		if(client.changing){return 0}
		client.changing=1
		var/num=1
		while(kits[num]!=job){num+=1}
		if(num-1==0){num=kits.len+1}
		SetKit(kits[--num])
		client.changing=0
	KitRight()
		if(client.changing){return 0}
		client.changing=1
		var/num=1
		while(kits[num]!=job){num+=1}
		if(num+1>kits.len){num=0}
		SetKit(kits[++num])
		client.changing=0
	HairLeft()
		if(client.changing){return 0}
		client.changing=1
		var/num=1
		var/def/race/R=locate(subrace)
		var/icon/i
		if(gender=="male")
			num=R.hairstyles.Find(hairstyle)
			if(num-1==0||num==0){num=R.hairstyles.len+1}
			i=new('hair.dmi',R.hairstyles[--num])
			hairstyle=R.hairstyles[num]
		else if(gender=="female")
			num=R.femhairstyles.Find(hairstyle)
			if(num-1==0||num==0){num=R.femhairstyles.len+1}
			i=new('fhair.dmi',R.femhairstyles[--num])
			hairstyle=R.femhairstyles[num]
		i=swapcolors(i,ter_clr)
		iAdjust("hair",i)
		Adjust()
		var/def/hair/H=GetHairStyle(src)
		if(H) src<<output(H.name,"lblHairStyleName")
		client.changing=0
	HairRight()
		if(client.changing){return 0}
		client.changing=1
		var/num=1
		var/def/race/R=locate(subrace)
		var/icon/i
		if(gender=="male")
			num=R.hairstyles.Find(hairstyle)
			if(num+1>R.hairstyles.len){num=0}
			i=new('hair.dmi',R.hairstyles[++num])
			hairstyle=R.hairstyles[num]
		else if(gender=="female")
			num=R.femhairstyles.Find(hairstyle)
			if(num+1>R.femhairstyles.len){num=0}
			i=new('fhair.dmi',R.femhairstyles[++num])
			hairstyle=R.femhairstyles[num]
		i=swapcolors(i,ter_clr)
		iAdjust("hair",i)
		Adjust()
		var/def/hair/H=GetHairStyle(src)
		if(H) src<<output(H.name,"lblHairStyleName")
		client.changing=0
	SkinColor()
		if(client.changing){return 0}
		client.changing=1
		client.selected="skin"
		UpdatePalette()
		client.changing=0
	HairColor()
		if(client.changing){return 0}
		client.changing=1
		client.selected="hair"
		UpdatePalette()
		client.changing=0
	EyeColor()
		if(client.changing){return 0}
		client.changing=1
		client.selected="eyes"
		UpdatePalette()
		client.changing=0

	CharDone()
		if(name==key)
			switch(alert("Your character's name is currently the same as your key; is this what you want?","Confirm Name","Yes","No"))
				if("No")
					call(src,"SetName")()
					return 0
		EndCreation()

	IncStr()
		IncStat("strength")
	IncDex()
		IncStat("dexterity")
	IncCon()
		IncStat("constitution")
	IncInt()
		IncStat("intelligence")
	IncAwa()
		IncStat("awareness")
	IncCre()
		IncStat("creativity")
	IncPer()
		IncStat("personality")
	IncLuc()
		IncStat("luck")
	DecStr()
		DecStat("strength")
	DecDex()
		DecStat("dexterity")
	DecCon()
		DecStat("constitution")
	DecInt()
		DecStat("intelligence")
	DecAwa()
		DecStat("awareness")
	DecCre()
		DecStat("creativity")
	DecPer()
		DecStat("personality")
	DecLuc()
		DecStat("luck")

mob/proc
	SetKit(newkit)
		var/def/kit/K=locate(newkit)
		for(var/E/item in src)
			if(!(item.type in K.items)&&!istype(item,/E/clothes/underwear))
				item.Unequip(src)
				del item
		for(var/item in K.items)
			if(!(locate(item) in src))
				var/obj/O=new item(src)
				if(istype(O,/E)&&!("headgear" in O:wornon))
					O:Equip(src)
		var/obj/G/gold/g=(locate(/obj/G/gold) in src)
		if(!g)
			g=new(src)
		g.amount=K.gold*10
		g.Update_Suffix()
		job=newkit
		SetSkills()
		src<<output(job, "lblKit")
		UpdateInventory()

	SetRace(r,sr,increation=0)
		var/def/race/o=locate(sr)
		var/def/race/o2=locate(subrace)
		var/def/race/o3=locate(r)
		//icon=o:icon
		race=r
		subrace=sr
		icon_state=gender
		pri_clr=o:defaulttone
		if(!(sec_clr in o:eyecolors))
			sec_clr=o:eyecolors[1]
		if(!(ter_clr in o:haircolors))
			ter_clr=o:haircolors[1]

		if(increation)
			if(gender=="female")
				if(!(hairstyle in o:femhairstyles))
					hairstyle=o:femhairstyles[1]
			else if(!(hairstyle in o:hairstyles))
				hairstyle=o:hairstyles[1]
			if(!o2)
				o2=o
			for(var/v in o2:attribute)
				attribute[v]-=o2:attribute[v]
			for(var/v in o:attribute)
				attribute[v]+=o:attribute[v]
			SetSkills()
			HelpDisplay("[race] ([subrace])","[subrace]: [o.history] \n\n[race]: [o3.history]")
			src<<output(race, "lblRace")
			src<<output(subrace, "lblSRace")
			var/def/hair/H=GetHairStyle(src)
			if(H) src<<output(H.name,"lblHairStyleName")
			UpdatePalette()
			UpdateStats()
			UpdateUndies()
		LightInitialize("[initial(o:icon)]")

	SetGender(g)
		if(client.changing){return 0}
		client.changing=1
		if(gender!=g)
			gender=g
			icon_state=gender
			var/icon/i
			var/def/race/o=locate(subrace)
			UpdateUndies()
			for(var/E/E in src)
				E.Unequip(src)
				E.Equip(src)
			if(gender=="female")
				if(!(hairstyle in o:femhairstyles))
					hairstyle=o:femhairstyles[1]
				i=new('fhair.dmi',hairstyle)
			if(gender=="male")
				if(!(hairstyle in o:hairstyles))
					hairstyle=o:hairstyles[1]
				i=new('hair.dmi',hairstyle)
			if(i)
				i=swapcolors(i,ter_clr)
				iAdjust("hair",i)
			var/def/hair/H=GetHairStyle(src)
			if(H) src<<output(H.name,"lblHairStyleName")
			UpdateStats()
			Adjust()
		usr.client.changing=0

	SetSkills()
		var/def/race/o=locate(subrace)
		var/def/kit/o2=locate(job)
		for(var/v in skills){skills[v]=0}
		if(o)
			for(var/v in o:skills)
				incSkill(v,25*o:skills[v])
		if(o2)
			for(var/v in o2:skills)
				incSkill(v,25*o2:skills[v])
		UpdateSkills()
	IncStat(t)
		var/def/race/R=locate(subrace)
		if(attribute[t]<R.attribute[t]+15&&client.points>0)
			client.points-=1
			attribute[t]+=5
		UpdateStats()
		SetSkills()

	DecStat(t)
		var/def/race/R=locate(subrace)
		if(attribute[t]>R.attribute[t]-10)
			client.points+=1
			attribute[t]-=5
		UpdateStats()
		SetSkills()

	UpdateUndies()
		var/color = "black"
		if(pri_clr in list("black","dark brown","dark muted rust","dark umber","dark amber",\
			"dark muted amber","dark sienna","dark muted salamander","dark muted orange",\
			"brown","khaki","muted sepia","muted salamander",\
			"dark veridian","dark khaki","dark muted brown","dark gray",\
			"midnight","dark blue","dark indigo","dark turquoise","dark midnight",\
			"dark muted red","dark muted salamander"))
			color = "light gray"
		for(var/E/clothes/underwear/u in usr)
			del u
		if(usr:gender=="female")
			var/E/clothes/underwear/bra/b=new(usr,color)
			b.Equip(usr)
			var/E/clothes/underwear/panties/p=new(usr,color)
			p.Equip(usr)
		else
			var/E/clothes/underwear/briefs/b=new(usr,color)
			b.Equip(usr)



HUD/creation
	icon='creation.dmi'
	palette
		//var/image/no
		icon_state="color"
		New(Loc,color)
			var/icon/i=new('creation.dmi',"color")
			name=color
			i=swapcolors(i,name)
			icon=i
			tag="palette_[name]"
		Click()
			if(usr.client.selected=="hair")
				usr.ter_clr=name
				if(winget(usr, "hairwindow", "is-visible") == "true")
					usr:UpdateCost()
			else if(usr.client.selected=="eyes")
				usr.sec_clr=name
			else if(usr.client.selected=="skin")
				usr.pri_clr=name
				usr:UpdateUndies()
			usr.LightInitialize()
			usr.UpdatePalette()

	gender
		icon='buttons.dmi'
		icon_state="male"
		Click()
			if(usr.client.changing){return 0}
			usr.client.changing=1
			if(usr:gender!=icon_state)
				usr:gender=icon_state
				usr:icon_state=usr:gender
				var/icon/i
				usr:UpdateUndies()
				var/def/race/o=locate(usr:subrace)
				if(gender=="female"&&!(usr:hairstyle in o:femhairstyles))
					i=new('fhair.dmi',o:femhairstyles[1])
					usr.hairstyle=o:femhairstyles[1]
				else if(gender=="male"&&!(usr:hairstyle in o:hairstyles))
					i=new('hair.dmi',o:hairstyles[1])
					usr.hairstyle=o:hairstyles[1]
				if(i)
					i=swapcolors(i,usr:ter_clr)
					usr:iAdjust("hair",i)
				usr:UpdateStats()
				usr:Adjust()
			usr.client.changing=0
		male
			icon_state="male"
		female
			icon_state="female"
