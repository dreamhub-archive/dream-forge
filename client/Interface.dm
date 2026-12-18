mob/verb
	iconstretch()
		if(!client) return 0
		winset(src, "map", "icon-size=stretch")
	iconnormal()
		if(!client) return 0
		winset(src, "map", "icon-size=32x32")
	openguide()
		if(!client) return 0
		src << link("http://209.20.77.17/lrwiki/index.php?title=Game_Guide")
	openforum()
		if(!client) return 0
		src << link("http://lrforums.redomo.net/")
	openwiki()
		if(!client) return 0
		src << link("http://209.20.77.17/lrwiki/index.php?title=Main_Page")


var/global/equipsyns[]=list("ritem"="Right Hand","litem"="Left Hand",\
"rshoulder"="Right Shoulder","lshoulder"="Left Shoulder",\
"chestarmor"="Chest Armor","legarmor"="Leg Armor",\
"rglove"="Right Glove","lglove"="Left Glove",\
"headgear"="Head","face"="Face","neck"="Neck",\
"shirt"="Shirt","vest"="Vest","cloak"="Cloak",\
"pants"="Pants","footwear"="Feet","crown"="Crown",\
"underwearbottom"="Under Garment","underweartop"="Under Garment")
mob/proc
	UpdateStats()
		if(!client||!istype(src,/PC)) return 0
		var/items = 0
		if(client.titlescreen==-1)
			for(var/v in list("strength","constitution","dexterity","intelligence","awareness","creativity","personality","luck"))
				src << output(getStatTitle(v), "lbl[v]")
				var/def/race/r=locate(subrace)
				if(attribute[v]>=r.attribute[v]+15)
					//winset(src,"butI[v]","disable=true")
					while(attribute[v]>r.attribute[v]+15)
						src:DecStat(v)
				//else
				//	winset(src,"butI[v]","disable=false")
				if(attribute[v]<=r.attribute[v]-15)
					//winset(src,"butD[v]","disable=true")
					while(attribute[v]<r.attribute[v]-15)
						src:IncStat(v)
				//else
				//	winset(src,"butD[v]","disable=false")
			src<<output(client.points, "lblPoints")

		src << output(src, "stats:1,[++items]")
		src << output("[race] ([subrace])", "stats:2,[items]")
		for(var/vv in list("Strength","Constitution","Dexterity","Intelligence","Awareness","Creativity","Personality","Luck"))
			var/amnt=(!(++items%2))*2
			var/bkgnd="#[amnt][amnt][amnt]"
			winset(src, "stats", "style='body{background-color:[bkgnd];}\
			.reg {background-color:[bkgnd];color:white;}\
			.pro {background-color:[bkgnd];color:green;}\
			.con {background-color:[bkgnd];color:red;}'")
			src << output(skillrefs["attribute_[vv]"], "stats:1,[items]")
			var/tt="reg"
			if(tmpmisc["Pro_[vv]"]>0)
				tt="pro"
			else if(tmpmisc["Pro_[vv]"]<0)
				tt="con"

			//src << output(getStatTitle(vv), "stats:2,[items]")
			src << output("<a class='[tt]'>[getStatTitle(vv)]</a>", "stats:2,[items]")
		winset(src, "stats", "cells=2x[items]")

	UpdateSkills()
		if(!client||!istype(src,/PC)) return 0
		var/items = 0
		for(var/v in skills)
			if(isnum(skills["[v]"])&&skills["[v]"]>0)//&&getSkillTitle(s.icon_state)==s.suffix)
				var/obj/skill/S=locate("skill_[v];[getSkillTitle(v)]")
				if(S&&!istype(S,/obj/skill/technique))
					//winset(src, "skills", "current-cell=1,[++items]")
					var/amnt=(++items%2)*2
					winset(src, "skills", "style='body{background-color:#[amnt][amnt][amnt];}'")
					src << output(S, "skills:1,[items]")
					src << output(S.suffix, "skills:2,[items]")
		winset(src, "skills", "cells=2x[items]")
	UpdateInventory()
		if(!client) return 0
		if(container)
			UpdateContainer()
		var/items = 0
		if(cart&&cart.contents.len)
			for(var/obj/O in cart)
				if(istype(O,/E)&&O:equipped)
					continue   // don't show equipped items
				if(O.invisibility>100) continue
				var/icon/I=O.icon
				var/icon/i=icon('trade.dmi',"carted")
				i.Blend(icon(O.icon,O.icon_state),ICON_OVERLAY)
				O.icon=i
				var/amnt=2+(++items%2)*2
				winset(src, "inventory", "style='body{background-color:#[amnt][amnt]0;}'")
				src<<output(O, "inventory:1,[items]")
				src<<output("[O:suffix] ", "inventory:2,[items]")
				O.icon=I
		for(var/obj/O in src)
			if(istype(O,/E)&&O:equipped)
				continue   // don't show equipped items
			if(O.invisibility>100) continue
			// Need to check if item is stolen in future
			var/amnt=(++items%2)*2
			if(istype(O,/obj/G)&&O:evidence)
				winset(src, "inventory", "style='body{background-color:#[amnt+5]00;}'")
				src<<output(O, "inventory:1,[items]")
				src<<output("[O:suffix] ", "inventory:2,[items]")
			else
				winset(src, "inventory", "style='body{background-color:#[amnt][amnt][amnt];}'")
				src<<output(O, "inventory:1,[items]")
				src<<output("[O:suffix] ", "inventory:2,[items]")
		winset(src, "inventory", "cells=2x[items]")  // cut off any remaining cells

	UpdateEquipment()
		if(!client) return 0
		//if(container||misc["container"])
		//	return UpdateContainer()
		//winset(usr, "invchild", "left=equipmentpane")
		var/items = 0
		for(var/slot in equipsyns)
			if(equipment[slot]&&isobj(equipment[slot]))
				var/obj/O=equipment[slot]
				if(cart&&(O in cart))
					var/amnt=2+(++items%2)*2
					winset(src, "equipment", "style='body{background-color:#[amnt][amnt]0;}'")
				else if(istype(O,/obj/G)&&O:evidence)
					var/amnt=(++items%2)*2
					winset(src, "equipment", "style='body{background-color:#[amnt+5]00;}'")
				else
					var/amnt=(++items%2)*2
					winset(src, "equipment", "style='body{background-color:#[amnt][amnt][amnt];}'")
				src << output(equipsyns[slot], "equipment:1,[items]")
				src << output(O, "equipment:2,[items]")
		winset(src, "equipment", "cells=2x[items]")  // cut off any remaining rows

	UpdateContainer()
		if(!client) return 0
		if(!container)
			src<<output("None", "containerlbl")
			winset(src, "container", "cells=2x0")
		else if(istype(container,/obj/furniture/table))
			var/items=0
			src<<output(capitalize(container.name), "containerlbl")
			var/amnt=(++items%2)*2
			winset(src, "container", "style='body{background-color:#333;}'")
			var/obj/o=locate("Shared Tablespace")
			src<<output(o, "container:1,[items]")
			var/list/L=container:GetObjs(0)
			src << output("[(L.len)?("[L.len] item\s"):("empty")]", "container:2,[items]")

			for(var/obj/G/O in L)
				amnt=(++items%2)*2
				winset(src, "container", "style='body{background-color:#[amnt][amnt][amnt];}'")
				src<<output(O, "container:1,[items]")
				src << output(O:suffix, "container:2,[items]")

			amnt=(++items%2)*2
			winset(src, "container", "style='body{background-color:#333;}'")
			o=locate("Personal Tablespace")
			src<<output(o, "container:1,[items]")
			L=container:GetObjs(dir)
			src << output("[(L.len)?("[L.len] item\s"):("empty")]", "container:2,[items]")

			for(var/obj/G/O in L)
				amnt=(++items%2)*2
				winset(src, "container", "style='body{background-color:#[amnt][amnt][amnt];}'")
				src<<output(O, "container:1,[items]")
				src << output(O:suffix, "container:2,[items]")
			winset(src, "container", "cells=2x[items]")  // cut off any remaining cells
		else
			var/items=0
			var/n=capitalize(container.name)
			if(istype(container,/turf))
				n="Ground"
			src<<output(n, "containerlbl")
			for(var/obj/G/O in container)
				var/amnt=(++items%2)*2
				winset(src, "container", "style='body{background-color:#[amnt][amnt][amnt];}'")
				src<<output(O, "container:1,[items]")
				src << output(O:suffix, "container:2,[items]")
			winset(src, "container", "cells=2x[items]")  // cut off any remaining cells
			if(!items&&isturf(container))
				SwapContainer()
				UpdateContainer()
	UpdatePalette()
		if(!client) return 0
		var/n=0
		if(client.selected)
			var/def/race/R=locate(subrace)
			var/list/ll
			if(client.selected=="hair")
				ll=R.haircolors
			if(client.selected=="eyes")
				ll=R.eyecolors
			if(client.selected=="skin")
				ll=R.skintones
			for(var/vv in ll)
				var/HUD/creation/palette/PP = locate("palette_[vv]")
				if(!PP)
					PP = new(Locate(1,1,"Characters"),vv)
				if(PP)
					winset(src, "creationwindow.palette", "current-cell=1,[++n]")
					winset(src, "hairwindow.palette", "current-cell=1,[n]")
					src<<output(PP, "creationwindow.palette")
					src<<output(PP, "hairwindow.palette")
			winset(src, "creationwindow.palette", "cells=1x[n]")  // cut off any remaining cells
			winset(src, "hairwindow.palette", "cells=1x[n]")  // cut off any remaining cells
		var/icon/I=new('creation.dmi',"color")
		I=swapcolors(I,ter_clr)
		var/iconfile = fcopy_rsc(I)
		winset(src, "creationwindow.butHairC", "image=\ref[iconfile]")
		winset(src, "hairwindow.butHairC", "image=\ref[iconfile]")
		I=new('creation.dmi',"color")
		I=swapcolors(I,sec_clr)
		iconfile = fcopy_rsc(I)
		winset(src, "butEyeC", "image=\ref[iconfile]")
		I=new('creation.dmi',"color")
		I=swapcolors(I,pri_clr)
		iconfile = fcopy_rsc(I)
		winset(src, "butSkinC", "image=\ref[iconfile]")

	UpdateParty()
		if(!client) return 0
		var/nn=0
		if(party)
			var/amnt=(++nn%2)*2
			winset(src, "party", "style='body{background-color:#333;}'")
			src<<output("[party.name]", "party:1,[nn]")
			src<<output("", "party:2,[nn]")
			amnt=(++nn%2)*2
			winset(src, "party", "style='body{background-color:#[amnt][amnt][amnt];}'")
			src<<output(party.leader, "party:1,[nn]")
			src<<output("", "party:2,[nn]")
			for(var/mob/MM in (party.members-party.leader))
				amnt=(++nn%2)*2
				winset(src, "party", "style='body{background-color:#[amnt][amnt][amnt];}'")
				src<<output(MM, "party:1,[nn]")
				src<<output("", "party:2,[nn]")
			amnt=(++nn%2)*2
			winset(src, "party", "style='body{background-color:#333;}'")
			src<<output("Outstanding Invites:", "party:1,[nn]")
			src<<output("", "party:2,[nn]")
			var/was=nn
			for(var/Social/Party_Invite/PI)
				if(PI.party==party)
					amnt=(++nn%2)*2
					winset(src, "party", "style='body{background-color:#[amnt][amnt][amnt];}'")
					src<<output(PI, "party:1,[nn]")
					src<<output(PI.invited.name, "party:2,[nn]")
			if(nn==was)
				amnt=(++nn%2)*2
				winset(src, "party", "style='body{background-color:#[amnt][amnt][amnt];}'")
				src<<output("None", "party:1,[nn]")
				src<<output("", "party:2,[nn]")
		else
			var/amnt=(++nn%2)*2
			winset(src, "party", "style='body{background-color:#333;}'")
			src<<output("Party Invites:", "party:1,[nn]")
			src<<output("", "party:2,[nn]")
			for(var/Social/Party_Invite/PI)
				if(PI.invited==src)
					amnt=(++nn%2)*2
					winset(src, "party", "style='body{background-color:#[amnt][amnt][amnt];}'")
					src<<output(PI, "party:1,[nn]")
					src<<output("", "party:2,[nn]")
			if(nn>1)
				amnt=(++nn%2)*2
				winset(src, "party", "style='body{background-color:#[amnt][amnt][amnt];}'")
				src<<output("(Double-click an invite to accept)", "party:1,[nn]")
				src<<output("", "party:2,[nn]")
			else
				amnt=(++nn%2)*2
				winset(src, "party", "style='body{background-color:#[amnt][amnt][amnt];}'")
				src<<output("You currently have no party invites.", "party:1,[nn]")
				src<<output("", "party:2,[nn]")
		winset(src, "party", "cells=2x[nn]")  // cut off any remaining rows

	UpdateCombat(updatereqs=1)
		if(!client) return 0
		var/nn=0
		if(!abilities.len)
			InitializeAbilities()
		if(!technique)
			for(var/vv in skills)
				if(istype(locate("skill_[vv];[getSkillTitle(vv)]"),/obj/skill/technique))
					technique=locate("skill_[vv];[getSkillTitle(vv)]")
					break
			if(!technique)
				technique=locate("skill_Untrained - Balanced;beginner")
		var/amnt=(++nn%2)*2
		winset(src, "combat", "style='body{background-color:#333;}'")
		src<<output("Current Technique:", "combat:1,[nn]")
		src<<output("", "combat:2,[nn]")
		amnt=(++nn%2)*2
		winset(src, "combat", "style='body{background-color:#[amnt][amnt][amnt];}'")
		src<<output(technique, "combat:1,[nn]")
		src<<output(technique.suffix, "combat:2,[nn]")
		amnt=(++nn%2)*2
		winset(src, "combat", "style='body{background-color:#333;}'")
		src<<output("Current Stance:", "combat:1,[nn]")
		src<<output("", "combat:2,[nn]")
		amnt=(++nn%2)*2
		winset(src, "combat", "style='body{background-color:#[amnt][amnt][amnt];}'")
		if(stance)
			src<<output(stance, "combat:1,[nn]")
			src<<output(stance.suffix, "combat:2,[nn]")
		else
			src<<output("None", "combat:1,[nn]")
			src<<output("", "combat:2,[nn]")
		amnt=(++nn%2)*2
		winset(src, "combat", "style='body{background-color:#333;}'")
		src<<output("Armor Weight: [NumToFullWeight["[tmpmisc["AW"]]"]]", "combat:1,[nn]")
		src<<output("", "combat:2,[nn]")
		amnt=(++nn%2)*2
		winset(src, "combat", "style='body{background-color:#333;}'")
		src<<output("Abilities:", "combat:1,[nn]")
		src<<output("", "combat:2,[nn]")
		var/list/locked[]=list()
		var/count=nn
		for(var/aa in abilities["particular_[technique.name]"])
			if(updatereqs)
				aa:ReqsMet(src)
			if(aa:locked)
				locked+=aa
			else
				amnt=(++nn%2)*2
				winset(src, "combat", "style='body{background-color:#[amnt][amnt][amnt];}'")
				src<<output(aa, "combat:1,[nn]")
				src<<output("Particular", "combat:2,[nn]")
		for(var/aa in (abilities["refined_[technique.parent]"]-abilities["particular_[technique.name]"]))
			if(updatereqs)
				aa:ReqsMet(src)
			if(aa:locked)
				locked+=aa
			else
				amnt=(++nn%2)*2
				winset(src, "combat", "style='body{background-color:#[amnt][amnt][amnt];}'")
				src<<output(aa, "combat:1,[nn]")
				src<<output("Refined", "combat:2,[nn]")
		for(var/aa in (abilities["generalized"]-abilities["refined_[technique.parent]"]-abilities["particular_[technique.name]"]))
			if(updatereqs)
				aa:ReqsMet(src)
			if(aa:locked)
				locked+=aa
			else
				amnt=(++nn%2)*2
				winset(src, "combat", "style='body{background-color:#[amnt][amnt][amnt];}'")
				src<<output(aa, "combat:1,[nn]")
				src<<output("Generalized", "combat:2,[nn]")
		for(var/aa in locked)
			amnt=(++nn%2)*2
			winset(src, "combat", "style='body{background-color:#[amnt][amnt][amnt];}'")
			src<<output(aa, "combat:1,[nn]")
			src<<output("Unavailable", "combat:2,[nn]")
		if(updatereqs)
			for(var/aa in (abilities["all"]-abilities["generalized"]-abilities["refined_[technique.parent]"]-abilities["particular_[technique.name]"]))
				aa:ReqsMet(src)

		if(count==nn)
			amnt=(++nn%2)*2
			winset(src, "combat", "style='body{background-color:#[amnt][amnt][amnt];}'")
			src<<output("No available abilities", "combat:1,[nn]")
			src<<output("","combat:2,[nn]")
		amnt=(++nn%2)*2
		winset(src, "combat", "style='body{background-color:#333;}'")
		src<<output("Known Techniques:", "combat:1,[nn]")
		src<<output("", "combat:2,[nn]")

		for(var/vv in skills)
			var/obj/skill/technique/SS=locate("skill_[vv];[getSkillTitle(vv)]")
			if(istype(SS,/obj/skill/technique))
				amnt=(++nn%2)*2
				winset(src, "combat", "style='body{background-color:#[amnt][amnt][amnt];}'")
				src << output(SS, "combat:1,[nn]")
				src << output(SS.suffix, "combat:2,[nn]")

		amnt=(++nn%2)*2
		winset(src, "combat", "style='body{background-color:#333;}'")
		src<<output("Combat Skills In Use:", "combat:1,[nn]")
		src<<output("", "combat:2,[nn]")
		for(var/vv in tmpmisc["combatskills"])
			var/obj/skill/SS=locate("skill_[vv];[getSkillTitle(vv)]")
			if(SS)
				amnt=(++nn%2)*2
				winset(src, "combat", "style='body{background-color:#[amnt][amnt][amnt];}'")
				if(vv in technique.skills["primary"])
					src << output("Important", "combat:2,[nn]")
				else if(vv in technique.skills["secondary"])
					src << output("Suggested", "combat:2,[nn]")
				else if(vv in technique.skills["average"])
					src << output("Usable", "combat:2,[nn]")
				else
					src << output("Neglected", "combat:2,[nn]")
				src << output(SS, "combat:1,[nn]")
		winset(src, "combat", "cells=2x[nn]")  // cut off any remaining rows




	HelpDisplay(title,msg,obj/O)
		//winset(src, "helpout")
		src << output(title, "helptitleout")
		//if(O)
		//	src << output(O, "helpgrid")
		src << output(null, "helpout")
		src << output(msg, "helpout")

proc/UpdateContainers(atom/O,atom/L) // Actually updates containers
	if(!O) return 0
	if(istype(L,/obj/furniture)||istype(L,/obj/G/container))
		for(var/mob/M in range(1,L))
			if(M.container==L)
				M.UpdateContainer()
		if(L.loc&&ismob(L.loc))
			L.loc:UpdateContainer()
	else if(istype(L,/turf))
		for(var/mob/M in L)
			if(M.container==L)
				M.UpdateContainer()
			else if(O&&!M.container&&M.GetFloor()==O.GetFloor())
				M.SwapContainer(L)
	else if(istype(L,/mob))
		L:UpdateInventory()

def/abstract // All this stuff does is make sure the Interface graphics get packaged with the game
	includeimages
		var/icon/darkstone='darkstone.png'
		var/icon/lightstone='lightstone.png'
		var/icon/pager='pager.png'
		var/icon/pagel='pagel.png'
		var/icon/brownleather='brownleather.png'
		var/icon/brownleatherl='brownleatherl.png'
		var/icon/brownleatherr='brownleatherr.png'
		var/icon/cornerl='cornerl.png'
		var/icon/cornerr='cornerr.png'
		var/icon/bookx='xbutton.png'
		var/icon/roughwood='roughwood.dmi'

