E
	parent_type=/obj/G
	Move(NewLoc,Dir)
		if(equipped==1){return 0}
		..()
	var/equipped=0
	var/genderstate=0
	gender="neuter"
	var/material
	var/strength=0
	var/speed=0
	var/tmp/list/abilitymods=list()

	var/xdiff=0
	var/ydiff=0
	worth=5
	pri_clr="Black"
	sec_clr="none"
	ter_clr="none"
	var/tmp/list/wornon[]=list("shirt")
	var/tmp/list/norace[]=list()
	Update_Suffix()
		if(wt&&wt!="Unarmored")
			var/obj/skill/S=locate("skill_[wt];proficient")
			if(S)
				suffix=S.name
	FindInText(msg)
		if(findtext(msg,filterpunctuation(lowertext("[material] name"))))
			return 1
		return 0
	Write()
		icon=initial(icon)
		//if(material&&istype(material,/material))
		//	material=material:tag
		..()

		//if(material){material=locate("[material]")}
		ReSwapColors()
		//LightInitialize(sourcei)
		//mouse_drag_pointer=initial(mouse_drag_pointer)
	Read()
		..()
		Update_Suffix()
		//if(material){material=locate("[material]")}
		//LightInitialize(sourcei)
		ReSwapColors() // This was commented out for awhile
	New(loc,pclr,sclr,tclr,cust,mat) // cust isn't being used right now
		if(mat)
			material=mat
		if(material&&materials[material])
			if(pri_clr == "none" || pri_clr == "Black")
				pri_clr=materials[material]["Color"]
			if(materials[material]["Value"])
				worth=round(worth*materials[material]["Value"])
		if(pclr){pri_clr=pclr}
		if(sclr&&sec_clr!="none"){sec_clr=sclr}
		if(tclr&&ter_clr!="none"){ter_clr=tclr}
		Update_Suffix()
		..()
	//Del()
	//	if(ismob(loc)&&equipped)
	//		Unequip(loc)
	//	..()
	Click()
		var/text
		if(istype(src,/E/weapon))
			text+="\nSpeed - [GetSpeedStrength(GetSpeed())]"
			text+="\nConsistency - [GetPersStrength(GetVariance())]"
			for(var/vv in list("Swing","Sweep","Swipe","Chop","Thrust"))
				text+="\n[vv] - [GetPowerStrength(GetAbility(vv)+GetStrength())]"
		usr.HelpDisplay(name,"[suffix?"([suffix])":""] [desc][text]",)

	DblClick()
		..()
		if(equipped==1&&((src in usr)||(src in usr:cart)))
			unequip()
		else if((src in usr)||(src in usr:cart))
			equip()
	verb/equip()
		set hidden=1
		if(usr.GetStatusEffect("Knocked Out")) return 0
		// For some reason, there was a var/n=name here instead of referring to [src] below...
		if(equipped==1)
			usr<<"That is already equipped."
		else if(!equipped&&Equip(usr))
			usr<<"You equip [src]."
			return 1
		else
			usr<<"You cannot equip that now."
		return 0
	proc/Equip(mob/M,updateinventory=1)
		if(!M) return
		var/list/origlist=wornon
		var/taken
		var/i
		var/b
		var/def/race/RO = locate(M.subrace)
		if(gender!="neuter"&&((RO&&RO.overridegender)?(RO.overridegender):(M.gender))!=gender)
			return 0
		// Handle two-handed weapons and dual-wielding
		if("ritem" in wornon)
			if("litem" in wornon) // This item is two-handed.
				if(M:equipment["ritem"]||M:equipment["litem"])
					var/E/T=M:equipment["ritem"]
					if(M:equipment["ritem"]&&!(T.Unequip(M,updateinventory)))
						taken="ritem"
					else if(M:equipment["litem"])
						T=M:equipment["litem"]
						if(!(T.Unequip(M,updateinventory)))
							taken="litem"

			else if("nodualwield" in wornon) // This item can be used with a shield but not another weapon
				if(M:weapons>0) // Can't use this with another weapon
					var/E/WW=M:equipment["ritem"]
					if(WW&&istype(WW,/E/weapon))
						if(!(WW.Unequip(M,updateinventory)))
							taken="ritem"
					WW=M:equipment["litem"]
					if(WW&&istype(WW,/E/weapon))
						if(!(WW.Unequip(M,updateinventory)))
							taken="litem"
				if(M:equipment["ritem"]&&!M:equipment["litem"])
					i="[sourcei][pri_clr][sec_clr][ter_clr]__[icon_state] equipl@x[0-xdiff]@y[ydiff]"
					b="[sourcei][pri_clr][sec_clr][ter_clr]__[icon_state] equipbl@x[0-xdiff]@y[ydiff]"
					wornon+="litem"
					wornon-="ritem"
				else if(M:equipment["ritem"]&&M:equipment["litem"])
					var/E/T=M:equipment["ritem"]
					if(!(T.Unequip(M,updateinventory)))
						if(M:equipment["litem"])
							T=M:equipment["litem"]
							if(!(T.Unequip(M,updateinventory)))
								taken="litem"
			else // This item requires only one hand
				if(istype(src,/E/weapon)&&M:equipment["nodualwield"])
					var/E/WW=M:equipment["nodualwield"]
					if(WW&&istype(WW,/E/weapon))
						if(!(WW.Unequip(M,updateinventory)))
							taken="nodualwield"
				if(M:equipment["ritem"]&&!M:equipment["litem"])
					i="[sourcei][pri_clr][sec_clr][ter_clr]__[icon_state] equipl@x[0-xdiff]@y[ydiff]"
					b="[sourcei][pri_clr][sec_clr][ter_clr]__[icon_state] equipbl@x[0-xdiff]@y[ydiff]"
					wornon+="litem"
					wornon-="ritem"
				else if(M:equipment["ritem"]&&M:equipment["litem"])
					var/E/T=M:equipment["ritem"]
					if(!(T.Unequip(M,updateinventory)))
						if(M:equipment["litem"])
							T=M:equipment["litem"]
							if(!(T.Unequip(M,updateinventory)))
								taken="litem"
		else
			for(var/t in wornon)
				if(M:equipment["[t]"])
					var/E/T=M:equipment["[t]"]
					if(T.Unequip(M,updateinventory))
						continue
					else
						taken=t
						break
		// Actual equipping
		if(!equipped&&!taken&&!(M.subrace in norace)&&!(M.race in norace))
			equipped=1
			var/is = "[icon_state] equip"
			if(("litem" in wornon)&&!("ritem" in wornon))
				is+="l"
			if(!genderstate&&!i)
				i="[sourcei][pri_clr][sec_clr][ter_clr]__[is]@x[xdiff]@y[ydiff]"
				b="[sourcei][pri_clr][sec_clr][ter_clr]__[is]b@x[xdiff]@y[ydiff]"
			else if(!i)
				is +=" [((RO&&RO.overridegender)?(RO.overridegender):(M.gender))]"
				i="[sourcei][pri_clr][sec_clr][ter_clr]__[is]@x[xdiff]@y[ydiff]"
				b="[sourcei][pri_clr][sec_clr][ter_clr]__[is]b@x[xdiff]@y[ydiff]"
			for(var/t in wornon)
				if(t=="weapon") continue
				M:equipment["[t]"]=src
				if("[t]" in equiplist){M:icons["[t]"]=icon(icon,is);M:iconoffsets["[t]"]=i}
				if("[t]b" in equiplist){M:icons["[t]b"]=icon(icon,"[is]b");M:iconoffsets["[t]b"]=b}
				if(t=="headgear"&&"[icon_state] mask" in icon_states(icon)){M:icons["headmask"]=icon(icon,"[icon_state] mask")}
				if(t=="neck"&&"[icon_state] mask" in icon_states(icon)){M:icons["neckmask"]=icon(icon,"[icon_state] mask")}
				if(t=="face"&&"[icon_state] mask" in icon_states(icon)){M:icons["facemask"]=icon(icon,"[icon_state] mask")}
				if(t=="crown"&&"[icon_state] mask" in icon_states(icon)){M:icons["crownmask"]=icon(icon,"[icon_state] mask")}
				M:AdjustOne(t)
				//if(material)
				//	M:armor+=material:armor
			wornon=origlist
			if(("litem" in wornon)&&!("ritem" in wornon))
				wornon-="litem"
				wornon+="ritem"
			if(M.client&&updateinventory)
				M.UpdateInventory()
				M.UpdateEquipment()
			Equipped(M)
			return 1
		else
			if(("litem" in wornon)&&!("ritem" in wornon))
				wornon-="litem"
				wornon+="ritem"
			return 0
	verb/unequip()
		set hidden=1
		if(usr.GetStatusEffect("Knocked Out")) return 0
		if(Unequip(usr)==1)
			usr<<"You unequip [src]."
			return 1
		else if(equipped)
			usr<<"You fail to unequip [src]."
		else
			usr<<"That item is not equipped."
		return 0
	proc/Unequip(mob/M,updateinventory=1,dontalterstats=0)
		if(equipped&&M)
			equipped=0
			// Remove this after a character wipe
			for(var/t in M:equipment)
				if(M:equipment["[t]"]==src)
					M:equipment["[t]"]=null
					// Fix: There were deletes for these M:icons[] instead of nulls
					if(t=="headgear"){M:icons["headmask"]=null}
					else if(t=="neck"){M:icons["neckmask"]=null}
					else if(t=="face"){M:icons["facemask"]=null}
					else if(t=="crown"){M:icons["crownmask"]=null}
					M:AdjustOne(t,1)
					// The following two lines were commented out.  They weren't apparently necessary.
					if(t in equiplist) M:icons["[t]"]=null
					if("[t]b" in equiplist) M:icons["[t]b"]=null
			if(M.client&&updateinventory)
				M.UpdateInventory()
			M.UpdateEquipment()
			if(!dontalterstats)
				Unequipped(M)
			return 1

		else
			return 0

	proc/Equipped(mob/MM)
		if(wt in list("LightArm","MedArm","HeavyArm"))
			MM.RemCombatSkill(NumToWeight["[MM.getAW()]"])
			MM.ArmorCalc()
			MM.AddCombatSkill(NumToWeight["[MM.getAW()]"])
		var/list/LL=GetAbilityList()
		for(var/vv in LL)
			if(vv in list("Swing","Swipe","Thrust","Chop","Sweep"))
				MM.tmpmisc["Pro_[vv]"]+=(LL[vv]*wornon.len)
			else
				MM.tmpmisc[vv]+=(LL[vv]*wornon.len)
		if(istype(src,/E/weapon))
			MM.attackspeed+=GetSpeed()
			MM.damage+=GetStrength()
			MM.weapons++
			MM.AddCombatSkill("[src:prof]")
			MM.AddCombatSkill(wt)
			MM.incDefense("Parry",0)
			MM.damagevar+=strength
			MM.damagetypes+=src:damagetype
		if(istype(src,/E/shield))
			MM.shields++
			MM.incDefense("Block",src:blockpercent)
		MM.UpdateCombat(1)

	proc/Unequipped(mob/MM)
		if(wt in list("Unarmored","LightArm","MedArm","HeavyArm"))
			MM.RemCombatSkill(NumToWeight["[MM.getAW()]"])
			MM.ArmorCalc()
			MM.AddCombatSkill(NumToWeight["[MM.getAW()]"])
		var/list/LL=GetAbilityList()
		for(var/vv in LL)
			if(vv in list("Swing","Swipe","Thrust","Chop","Sweep"))
				MM.tmpmisc["Pro_[vv]"]-=(LL[vv]*wornon.len)
			else
				MM.tmpmisc[vv]-=(LL[vv]*wornon.len)
		if(istype(src,/E/weapon))
			MM.attackspeed-=GetSpeed()
			MM.damage-=GetStrength()
			MM.weapons--
			MM.RemCombatSkill("[src:prof]")
			MM.RemCombatSkill(wt)
			MM.incDefense("Parry",0)
			MM.damagevar-=strength
			MM.damagetypes-=src:damagetype
		if(istype(src,/E/shield))
			MM.shields--
			MM.incDefense("Block",-src:blockpercent)
		MM.UpdateCombat(1)

	proc/GetAbilityList()
		var/list/ll = materialmods[material]
		if(ll)
			var/list/LL = ll.Copy()
			for(var/vv in LL)
				if(!(vv in abilitymods))
					LL-=vv
			return abilitymods+LL
		return abilitymods
	proc/GetAbility(vv)
		if(material && (material in materialmods))
			return abilitymods[vv]+materialmods[material][vv]
		else
			return abilitymods[vv]
	proc/GetStrength()
		if(istype(src,/E/weapon)&&material)
			return materials[material]["Damage"]
		else if(material)
			return strength+materials[material]["Armor"]
	proc/GetVariance()
		if(istype(src,/E/weapon))
			return strength
	proc/GetSpeed()
		if(material)
			return speed+materials[material]["Speed"]

	proc/GetPersStrength(vv)
		if(vv>=8)
			return "Wild"
		else if(vv>=6)
			return "Wide"
		else if(vv>=4)
			return "Typical"
		else if(vv>=2)
			return "Tight"
		else
			return "Precise"
// Wild, Wide, Typical, Tight, Precise




