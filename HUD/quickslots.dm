HUD/quickslot
	var/list/obj/slotted[]=list()
	layer=99.5 // Higher than weather effects..
	icon='hud.dmi'
	New(client/C,sl)
		icon_state="light[rand(1,3)]"
		screen_loc=sl
		C:screen+=src
		owner=C
		..()
	Del()
		clear()
		..()
	verb/Clear()
		set src in world
		set category=null
		clear()
	proc/clear()
		slotted=new /list()
		overlays=null

	proc/Update()
		overlays=null
		for(var/atom/AA in slotted)
			overlays+=image(AA.icon,,initial(AA.icon_state),(AA.layer<99.5)?(layer):(AA.layer))
			if(istype(AA,/def/ability))
				overlays+=AA.overlays
				overlays+=AA.underlays
	proc/addItem(obj/O)
		if(O in slotted)
			remItem(O)
			return 0
		if(istype(O,/obj/skill/technique))
			var/obj/o=locate(/obj/skill/technique) in slotted
			if(o) remItem(o)
		else if(istype(O,/def/ability))
			var/obj/o=locate(/def/ability) in slotted
			if(o) remItem(o)
		else if(!istype(O,/E))
			clear()
		slotted+=O
		overlays+=image(O.icon,,initial(O.icon_state),(O.layer<99.5)?(layer):(O.layer))
		if(istype(O,/def/ability))
			overlays+=O.overlays
			overlays+=O.underlays
		return 1

	proc/remItem(obj/O)
		slotted-=O
		Update()

	DblClick()
		..()
		var/equipall=2
		for(var/E/O in slotted)
			if(!O.equipped&&equipall==2)
				equipall=-1
			else if(!O.equipped&&equipall==1)
				equipall=0
			else if(O.equipped&&equipall==2)
				equipall=1
			else if(O.equipped&&equipall==-1)
				equipall=0
		var/obj/skill/technique/TT=locate(/obj/skill/technique) in slotted
		// Use a technique first; in case other contents are dependent
		if(TT)
			TT.DblClick()
		for(var/obj/O in (slotted-TT))
			if(istype(O,/E))
				if(equipall==1)
					O:Unequip(usr)
				else if(equipall==-1||!O:equipped)
					O:Equip(usr)
			else
				O:DblClick()

	MouseDrop(over,Loc,nLoc,srccontrol,overcontrol,params)
		if(over&&istype(over,/HUD/quickslot))
			// Swap slots
			var/list/tmplist=overlays.Copy()
			overlays=over:overlays
			over:overlays=tmplist.Copy()
			tmplist=slotted.Copy()
			slotted=over:slotted
			over:slotted=tmplist.Copy()
		else
			clear()
mob/proc/RemQuickslot(O)
	if(!client) return
	for(var/HUD/quickslot/Q in client.screen)
		if(O in Q.slotted)
			Q.remItem(O)

mob/proc/SaveQuickslots()
	misc["quickslots"]=new /list()
	if(client)
		var/nn=1
		for(var/HUD/quickslot/QQ in client.screen)
			misc["quickslots"]["[nn]"]=list()
			var/mm=1
			for(var/atom/AA in QQ.slotted)
				if(istype(AA,/E))
					misc["quickslots"]["[nn]"]["[mm]"]=new /list()
					misc["quickslots"]["[nn]"]["[mm]"]["path"]=AA.type
					misc["quickslots"]["[nn]"]["[mm]"]["pri"]=AA:pri_clr
					misc["quickslots"]["[nn]"]["[mm]"]["sec"]=AA:sec_clr
					misc["quickslots"]["[nn]"]["[mm]"]["ter"]=AA:ter_clr
					mm++
				else
					misc["quickslots"]["[nn]"]["[mm]"]=new /list
					misc["quickslots"]["[nn]"]["[mm]"]["path"]=AA.type
					mm++
			nn++
mob/proc/LoadQuickslots()
	if(client)
		if(misc["quickslots"])
			var/nn=1
			for(var/HUD/quickslot/QQ in client.screen)
				for(var/vv in misc["quickslots"]["[nn]"])
					var/list/LL=misc["quickslots"]["[nn]"]["[vv]"]
					var/tt
					if(LL.len)
						tt=LL["path"]
					if(!tt) continue
					if(tt in typesof(/E))
						for(var/E/EE in src)
							if(istype(EE,tt)&&!(EE in QQ.slotted)&&EE.pri_clr==misc["quickslots"]["[nn]"][vv]["pri"]&&\
								EE.sec_clr==misc["quickslots"]["[nn]"][vv]["sec"]&&\
								EE.ter_clr==misc["quickslots"]["[nn]"][vv]["ter"])
								QQ.addItem(EE)
					else if(tt in typesof(/def/ability))
						var/def/ability/AB=(locate(tt) in abilities["all"])
						if(AB)
							QQ.addItem(AB)
					else if(tt in typesof(/obj/skill/technique))
						var/obj/skill/technique/TT=locate(tt)
						if(TT)
							QQ.addItem(TT)
				nn++


mob/proc/UpdateQuickslots(atom/AA)
	// If AA is supplied, update with respect to AA
	if(!client) return 0
	for(var/HUD/quickslot/QQ in client.screen)
		if(AA)
			if(AA in QQ.slotted)
				QQ.Update()
		else
			QQ.Update()


