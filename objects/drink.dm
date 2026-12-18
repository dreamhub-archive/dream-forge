obj/G/vessel
	Read()
		..()
		if(containsname)
			contains=locate("liquid_[containsname]")
			if(!contains)
				BuildPotion(containsname)
				contains=locate("liquid_[containsname]")
		else
			amnt=0
		UpdateSuffix()
		Color()
	gettable=1
	icon='drinks.dmi'

	New(L,d,txt)
		LightInitialize("[initial(icon)]")
		..()
		while(initializing) sleep(5)
		if(amnt==0)
			if(txt)
				Fill(txt)
			else
				Fill(suffix)
		UpdateContainers(src,L)

	var/amnt=0
	var/maxamnt=8
	var/containsname
	var/tmp/def/liquid/contains
	var/tmp/def/liquid/lastcontained
	desc="This is an empty vessel to carry fluids in."
	glass
		icon_state="glassf"
		worth=3
	shot_glass
		icon_state="shotf"
		worth=1
		maxamnt=1
	goblet
		maxamnt=4
		icon_state="gobletf"
		worth=10
	flask
		maxamnt=3
		icon_state="flaskf"
		worth=2
	vial
		maxamnt=2
		icon_state="vialf"
		worth=1
	mug
		icon_state="mugf"
		worth=4
	bottle
		maxamnt=20
		icon_state="bottlef"
		worth=6
	pitcher
		maxamnt=40
		icon_state="pitcherf"
		worth=8
	Click()
		if(contains)
			usr.HelpDisplay(capitalize(contains.name),contains.desc,)
		else
			usr.HelpDisplay(capitalize(name),desc,)

	DblClick()
		if((src in usr)||(usr.container&&(src in usr.container))) Use(usr)

	MouseDrop(obj/over,sloc,oloc,sctrl,octrl)
		if(over==src) return 0
		/*if(usr.tmpmisc["Ingredients"]&&octrl=="C_potions.ingredients")
			// Add to a potion
			if(amnt&&!istype(contains,/def/liquid/potion))
				var/obj/G/vessel/VV = locate(/obj/G/vessel) in usr.tmpmisc["Ingredients"]
				if(VV)
					VV.Move(usr)
				over = usr.tmpmisc["Ingredients"]
		else if(usr.tmpmisc["Ingredients"]&&sctrl=="C_potions.ingredients")
			over = usr*/
		if(istype(over,/obj/G/vessel)&&((loc==usr)||(loc==usr.container)))
			over:FillFrom(src,usr)
			return 1
		..()

	proc/Fill(txt,fillamnt=-1)
		contains=locate("liquid_[txt]")
		if(fillamnt==-1)
			fillamnt = maxamnt
		if(!contains)
			UpdateSuffix(1)
			return 0
		containsname=txt// was contains.name
		amnt=fillamnt
		lastcontained=contains
		UpdateSuffix(1)
		return 1


	proc/FillFrom(obj/G/vessel/O,mob/M)
		if(!istype(O,/obj/G/vessel)||!O.contains||!O.amnt||amnt==maxamnt||(amnt>0&&contains!=O.contains)) return 0
		var/amntdif=min(maxamnt-amnt,O.amnt)
		if(amntdif>0)
			containsname=O.contains.name
			contains=locate("liquid_[O.containsname]")
			if(!contains) return 0
			if(amntdif==O.amnt)
				M<<"You empty the rest of the [contains.name] from the [O.name] into [(O.name==name)?"another":"your"] [name]."
				realview(1,M)-M<<"[M] empties the rest of the [contains.name] from the [O.name] into \his [name]."
			else
				M<<"You fill your [name] with [contains.name] from [(O.name==name)?"another":"the"] [O.name]."
				realview(1,M)-M<<"[M] fills \his [name] with [contains.name] from [(O.name==name)?"another":"the"] [O.name]."
			amnt+=amntdif
			O.amnt-=amntdif
			lastcontained=contains
			UpdateSuffix(1)
			O.UpdateSuffix()
		return 1

	proc/UpdateSuffix(updicon)
		if(contains&&amnt>0)
			suffix="[contains.name] - [amnt]/[maxamnt]"
		else
			amnt=0
			containsname=null
			contains=null
			suffix="empty - [amnt]/[maxamnt]"
			updicon=1
		if(updicon) Color()
		UpdateContainers(src,loc)
	proc/Color()
		mouse_drag_pointer=icon(icon,"[name]f")
		if(!contains)
			icon=initial(icon)
			icon_state="[name]f"
		else
			icon_state="[name][contains.style]"
			pri_clr=contains.pri_clr
			totranstype=contains.transtype
			ReSwapColors()
			var/icon/I=icon(icon)
			I.Blend(icon(initial(icon),"[name]f"),ICON_OVERLAY)
			icon=I



	proc/Use(mob/M)
		if(!M.map) return 0
		if(amnt>1 && contains)
			if(!contains)
				contains = lastcontained
			if(!contains)
				amnt = 0
			else
				M<<"You drink some [contains.name] from [src]."
				if(contains.alcohol)
					M.incIntox(contains.alcohol*(1-0.05*M.getSkillLevel("MithAlc")))
				contains.Effect(src,M)
				amnt-=1
		else if(amnt==1)
			M<<"You empty [src] of [contains.name]."
			realview(2,M)-M<<"[M] empties \his [name]."
			if(contains.alcohol)
				M.incIntox(contains.alcohol*(1-0.05*M.getSkillLevel("MithAlc")))
			contains.Effect(src,M)
			amnt-=1
		else M<<"[src] is empty."
		UpdateSuffix()
		..()

var/global/list/IntoxLevels[]=list("Gone"=0.8,"Plastered"=0.65,"Hammered"=0.5,"Drunk"=0.3,"Tipsy"=0.2,"Buzzed"=0.1,"Sober"=0)


mob/proc
	incIntox(amnt)
		//if(!("intoxication" in misc))
		//	misc["intoxication"]=0
		misc["intoxication"]+=amnt
		if(misc["intoxication"]>maxIntox())
			misc["intoxication"]=maxIntox()
		if(drunkCheck()>=IntoxLevels["Drunk"])
			// Only add XP if already drunk
			incSkill("MithAlc",amnt/(drunkCheck()*4))
	decIntox(amnt)
		//if(!("intoxication" in misc))
		//	misc["intoxication"]=0
		misc["intoxication"]-=amnt
		drunkCheck()


	drunkCheck()
		var/Max=maxIntox()
		var/orig=tmpmisc["drunk"]
		for(var/vv in IntoxLevels)
			if(misc["intoxication"]>Max*IntoxLevels[vv])
				if(orig!=IntoxLevels[vv])
					tmpmisc["drunk"]=IntoxLevels[vv]
					AddStatusEffect(vv)
				break
		if(misc["intoxication"]>=Max&&!GetStatusEffect("Knocked Out"))
			// Pass out
			AddStatusEffect("Knocked Out")
			realview(view,src)<<"[src] passes out."

		return tmpmisc["drunk"]

def/liquid
	var/tmp
		alcohol=0
		value=1
		pri_clr="red"
		style=""
		list/statusprops[]=list()
	var
		code=""

	New()
		..()
		if(name!="liquid")
			if(" [name]" in wordmatrix["Drinks"])
				del src
			tag="liquid_[name]"
			wordmatrix["Drinks"]+=" [name]"
	proc/Effect(obj/DrunkFrom, mob/DrunkBy)
		//world<<";[DrunkBy]"
		for(var/vv in statusprops)
			//world<<"[vv];[statusprops[vv]]"
			DrunkBy.AddStatusEffect(vv,statusprops[vv],statusprops[vv])
	proc/Code(newcode)
		code=newcode
		tag="liquid_[newcode]"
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
	desc="This liquid does not have a unique description yet."
	water
		pri_clr="light blue"
		transtype="heavy"
	milk
		pri_clr="white"
		value=2
		transtype="none"
	beer
		alcohol=1
		value=3
		pri_clr="dark yellow"
		transtype="medium"
		style="fizzy"
	ale
		alcohol=1
		value=3
		pri_clr="brown"
		transtype="medium"
		style="fizzy"
	Orecrestian_stout
		alcohol=2
		value=5
		pri_clr="dark brown"
		transtype="light"
		style="fizzy"
	Pontran_rum
		alcohol=8
		value=10
		pri_clr="dark red"
		transtype="medium"
	wild_rum
		alcohol=6
		value=8
		pri_clr="turquoise"
		transtype="medium"
	kai_nai_juice
		name="kai-nai juice"
		alcohol=1
		value=6
		pri_clr="light green"
		transtype="heavy"
	rum
		alcohol=7
		value=6
		transtype="heavy"
	Sharnean_wine
		alcohol=3
		value=20
		pri_clr="dark crimson"
		transtype="light"
	wine
		alcohol=3
		value=10
		pri_clr="dark red"
		transtype="light"
	Maskeian_vodka
		alcohol=9
		value=15
		pri_clr="gray"
		transtype="heavy"
	brandy
		alcohol=3
		value=15
		pri_clr="muted crimson"
		transtype="medium"
	whiskey
		alcohol=8
		value=8
		pri_clr="gold"
		transtype="medium"
	Darodinese_mead
		alcohol=8
		value=8
		pri_clr="gold"
		transtype="light"
	potion
		value=0
		name="liquid"
		pri_clr="gold"
		transtype="light"
