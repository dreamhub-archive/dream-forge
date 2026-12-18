var/global/list/MALE_STYLES = list("messy1","messy2","messy3","spiky1","spiky2","spiky3",\
			"tradesman1","tradesman2","tradesman3","ponbraids1","ponbraids2","ponbraids3",\
			"sharnean1","sharnean2","sharnean3","bald0")
var/global/list/FEMALE_STYLES = list("lbang1","lbang2","lbang3","rbang1","rbang2","rbang3","straight1","straight2","straight3",\
			"ponytail1","ponytail2","ponytail3","rellayers1","rellayers2","rellayers3","bald0")
NPC/barber
	job="barber"
	dialogue(mob/M,msg,lang)
		if(wordfinder(msg,"Haircut"))
			if(M.tmpmisc["sitting"]&&istype(M.tmpmisc["sitting"],/obj/furniture/chair/barber_chair))
				queue.Add(list("Move [M]_[rand(1,1000)]"=M))
				queue.Add(list("Haircut_[M]_[rand(1,1000)]"=list(M)))
			else
				Say("Please have a seat first.")
				queue.Cut(1,2)
			return
		..()

	EventCycle(world_time)
		..()
		if(!queue.len)
			return
		var/a=queue[1]
		var/A=copytext(a,1,findtext(a,"_"))
		switch(A)
			if("Haircut")
				var/list/l=queue["[a]"]
				if(!l||!l.len||!l[1])
					queue.Cut(1,2)
					return
				var/PC/M=l[1]
				if(M) M.StartHair()
				queue.Cut(1,2)

obj/furniture/chair/barber_chair
	icon='barber.dmi'
	stopdirs=1
	pixel_y=4
	Leaving(O)
		..()
		if(ismob(O))
			if(O:dir==turn(dir,180)&&!seating)
				Seat(O)
				return 0
			else if(seating==O&&O:dir==dir)
				seating=null
				O:tmpmisc["sitting"]=null
				O:pixel_x=0
				O:pixel_y=0
				O:density=1
				O:layer=round(O:layer)
				O:EndHair()
				O:Adjust()
				return 0
			else if(seating==O)
				return 0
		return 1
PC/proc
	StartHair()
		winset(src, "hairwindow", "is-visible=true")
		var/def/hair/H=GetHairStyle(src)
		if(H) src<<output(H.name,"hairwindow.lblHairStyleName")
		verbs+=typesof(/PC/hair/proc)
		client.selected="hair"
		tmpmisc["haircolor"] = ter_clr
		tmpmisc["hairstyle"] = hairstyle
		UpdatePalette()
	EndHair(bought=0)
		if(winget(src, "hairwindow", "is-visible") == "true")
			if(bought)
				var/obj/G/gold/G=locate(/obj/G/gold) in contents
				var/NPC/barber/bb = locate(/NPC/barber) in view(src)
				var/price=GetHairCutCost(locate("Hair_[gender]:[tmpmisc["hairstyle"]]"),tmpmisc["haircolor"],src)
				if(G.amount<price)
					if(bb)
						bb.Say("[bb.phrase("Sorry",src,1,0)], [bb.referPerson(src)], I don't think you can afford that.")
					return 0
				else if (price > 0)
					G.Move(bb,src,1,price)
					if(bb)
						bb.phrase("Trade Suggestion",src,1,1,price)
						bb.response["[tag]"]="thanks"
			else
				ter_clr = tmpmisc["haircolor"]
				hairstyle = tmpmisc["hairstyle"]
				var/icon/i
				if(gender=="male")
					i=new('hair.dmi',hairstyle)
				if(gender=="female")
					i=new('fhair.dmi',hairstyle)
				i=swapcolors(i,ter_clr)
				iAdjust("hair",i)
				Adjust()
				var/image/H=image('fx.dmi',src,"small poof",layer+1)
				H.pixel_y=9
				H.invisibility=invisibility
				flick("small poof",H)
				view(src)<<H
				spawn(8) del H

		verbs-=typesof(/PC/hair/proc)
		//if(client)
		winset(src, "hairwindow", "is-visible=false")
	UpdateCost()
		src<<output("Cost: [GetHairCutCost(locate("Hair_[gender]:[tmpmisc["hairstyle"]]"),tmpmisc["haircolor"],src)]","hairwindow.lblCost")


PC/hair/proc
	HairLeftB()
		var/num=1
		var/icon/i
		if(gender=="male")
			num=MALE_STYLES.Find(hairstyle)
			if(num-1==0||num==0){num=MALE_STYLES.len+1}
			i=new('hair.dmi',MALE_STYLES[--num])
			hairstyle=MALE_STYLES[num]
		else if(gender=="female")
			num=FEMALE_STYLES.Find(hairstyle)
			if(num-1==0||num==0){num=FEMALE_STYLES.len+1}
			i=new('fhair.dmi',FEMALE_STYLES[--num])
			hairstyle=FEMALE_STYLES[num]
		i=swapcolors(i,ter_clr)
		iAdjust("hair",i)
		Adjust()
		var/image/H=image('fx.dmi',src,"small poof",layer+1)
		H.pixel_y=9
		H.invisibility=invisibility
		flick("small poof",H)
		view(src)<<H
		spawn(8) del H
		var/def/hair/Hair=GetHairStyle(src)
		if(Hair) src<<output(Hair.name,"hairwindow.lblHairStyleName")
		UpdateCost()
	HairRightB()
		var/num=1
		var/icon/i
		if(gender=="male")
			num=MALE_STYLES.Find(hairstyle)
			if(num+1>MALE_STYLES.len){num=0}
			i=new('hair.dmi',MALE_STYLES[++num])
			hairstyle=MALE_STYLES[num]
		else if(gender=="female")
			num=FEMALE_STYLES.Find(hairstyle)
			if(num+1>FEMALE_STYLES.len){num=0}
			i=new('fhair.dmi',FEMALE_STYLES[++num])
			hairstyle=FEMALE_STYLES[num]
		i=swapcolors(i,ter_clr)
		iAdjust("hair",i)
		Adjust()
		var/image/H=image('fx.dmi',src,"small poof",layer+1)
		H.pixel_y=9
		H.invisibility=invisibility
		flick("small poof",H)
		view(src)<<H
		spawn(8) del H
		var/def/hair/Hair=GetHairStyle(src)
		if(Hair) src<<output(Hair.name,"hairwindow.lblHairStyleName")
		UpdateCost()
	HairColor()
		UpdatePalette()
	HairDone()
		EndHair(1)

proc/GetHairCutCost(def/hair/OldHair,OldColor,mob/M)
	var/price = 0
	var/def/hair/NewHair=GetHairStyle(M)
	if(!istype(NewHair,OldHair.type)&&!istype(OldHair,NewHair.type))//.type!=OldHair.parent_type&&NewHair.type!=OldHair.type&&NewHair.parent_type!=OldHair.type&&(NewHair.parent_type!=OldHair.parent_type||NewHair.parent_type==/def/hair/All_Male_Hairstyles||NewHair.parent_type==/def/hair/All_Female_Hairstyles))
		// New style is not derivative of old style
		price+=NewHair.price
	price+=5*abs(NewHair.length-OldHair.length)
	price+=OldColor!=M.ter_clr?10:0
	return price


proc/GetHairStyle(mob/M)
	if(M&&M.hairstyle)
		return locate("Hair_[M.gender]:[M.hairstyle]")
		/*for(var/def/hair/H)
			if(H.icon_state==M.hairstyle&&H.gender==M.gender)
				return H*/

proc/HairPicker(mob/M,msg)
	var/closest=0
	var/longest=0
	var/def/hair/Ret
	for(var/def/hair/H)
		if(ismob(M)&&H.gender!=M.gender) continue
		var/current=0
		var/list/l=list()
		l=text2list2(H.name)
		for(var/v in l)
			if(findtext(msg,v))
				current++
				if((current/l.len)>closest||((current/l.len)==closest&&l.len>longest))
					closest=(current/l.len)
					longest=l.len
					Ret=H
	return Ret

obj/furniture/wig_stand
	icon='barber.dmi'
	icon_state="wig stand"
	var/hairstyle="bald"
	stopdirs=1
	New()
		..()
		name="Wig stand - [hairstyle]"
		var/def/hair/NewHair=HairPicker(src,hairstyle)
		var/icon/i=new(NewHair.icon,NewHair.icon_state)
		i=swapcolors(i,pri_clr)
		overlays+=i



def/hair
	var/tmp/length=2
	var/tmp/price=5
	var/tmp/quality=1
	var/tmp/nationality
	icon='hair.dmi'
	New()
		tag="Hair_[gender]:[icon_state]"

	// Male styles:
	All_Male_Hairstyles
		gender="male"
		Bald
			name="Bald"
			length=0
			icon_state="bald0"
			quality=2
		Pon_Braids
			name="Pontran Braids"
			icon_state="ponbraids2"
			quality=2
			price=10
			nationality="Pontran"
			Short_Pon_Braids
				name="Short Pontran Braids"
				length=1
				icon_state="ponbraids1"
			Long_Pon_Braids
				name="Long Pontran Braids"
				length=3
				icon_state="ponbraids3"
		Messy
			name="Messy"
			length=2
			icon_state="messy2"
			Short_Messy
				name="Short Messy"
				length=1
				icon_state="messy1"
				quality=2
			Long_Messy
				name="Long Messy"
				length=3
				icon_state="messy3"
		Spiky
			name="Spiky"
			length=2
			icon_state="spiky2"
			price=7
			Short_Spiky
				name="Short Spiky"
				length=1
				icon_state="spiky1"
				quality=2
			Long_Spiky
				name="Long Spiky"
				length=3
				icon_state="spiky3"
		Sharnean
			name="Sharnean"
			length=2
			icon_state="sharnean2"
			quality=4
			nationality="Sharnean"
			Short_Sharnean
				name="Short Sharnean"
				length=1
				icon_state="sharnean1"
				quality=3
			Long_Sharnean
				name="Long Sharnean"
				length=3
				icon_state="sharnean3"
		Tradesman
			name="Tradesman"
			length=2
			icon_state="tradesman2"
			quality=2
			price=7
			Short_Tradesman
				name="Short Tradesman"
				length=1
				icon_state="tradesman1"
				quality=3
			Long_Tradesman
				name="Long Tradesman"
				length=3
				icon_state="tradesman3"

	// Female styles
	All_Female_Hairstyles
		gender="female"
		icon='fhair.dmi'
		Bald
			name="Bald"
			length=0
			icon_state="bald0"
		Straight
			name="Straight"
			length=2
			icon_state="straight2"
			quality=3
			Short_Straight
				name="Short Straight"
				length=1
				icon_state="straight1"
				quality=2
			Long_Straight
				name="Long Straight"
				length=3
				icon_state="straight3"
		Ponytail
			name="Ponytail"
			length=2
			icon_state="ponytail2"
			quality=2
			Short_Ponytail
				name="Short Ponytail"
				length=1
				icon_state="ponytail1"
			Long_Ponytail
				name="Long Ponytail"
				length=3
				icon_state="ponytail3"
		Left_Bang
			name="Left Bang"
			length=2
			icon_state="lbang2"
			quality=3
			price=7
			Short_Left_Bang
				name="Short Left Bang"
				length=1
				icon_state="lbang1"
				quality=2
			Long_Left_Bang
				name="Long Left Bang"
				length=3
				icon_state="lbang3"
		Right_Bang
			name="Right Bang"
			length=2
			icon_state="rbang2"
			quality=3
			price=7
			Short_Right_Bang
				name="Short Right Bang"
				length=1
				icon_state="rbang1"
				quality=2
			Long_Right_Bang
				name="Long Right Bang"
				length=3
				icon_state="rbang3"
		Relforsian_Weave
			name="Relforsian Weave"
			length=2
			icon_state="rellayers2"
			quality=4
			nationality="Relforsian"
			price=15
			Short_Relforsian_Weave
				name="Short Relforsian Weave"
				length=1
				icon_state="rellayers1"
				quality=3
			Long_Relforsian_Weave
				name="Long Relforsian Weave"
				length=3
				icon_state="rellayers3"