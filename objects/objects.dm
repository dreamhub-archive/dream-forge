obj
	New(L)
		..()
		if(istype(L,/obj/furniture)||istype(L,/obj/G/container))
			for(var/mob/M in range(1,L))
				if(M.container==L)
					M.UpdateContainer()
		else if(istype(L,/turf))
			for(var/mob/M in L)
				spawn(1)
					if(M.container==L)
						M.UpdateContainer()
					else if(!M.container&&M.GetFloor()==GetFloor())
						M.SwapContainer(L)

obj/G
	var/tmp/gettable=1
	var/tmp/stackable=0
	invisibility=1
	var/worth=0 //worth; how much the objects are worth, since alot of objects will be props and such, the worth defaults to 0
	var/evidence
	proc/FindInText(msg)
		if(findtext(lowertext(msg),filterpunctuation(lowertext(name))))
			return 1
		return 0
	proc/RemoveAmnt(num)
		Move(locate(1,1,1),,0,num)
		var/obj/G/GG = locate(type) in locate(1,1,1)
		del GG
	Move(atom/NewLoc,mob/M,D,amnt,extra) // extra==1:table
		var/atom/OldLoc=loc
		// This prevents players from picking up or moving objects that are on their tables
		//if(ismob(M)&&istype(loc,/obj/furniture/table))
		//	return 0
		if(amnt>amount) amnt=amount
		if(!NewLoc&&amnt>0)
			amount-=amnt
			if(amount<=0)
				del src
			Update_Suffix()
			return 0
		if(istype(NewLoc,/HUD/trade/cart))
			//var/L=loc
			NewLoc:AddItem(src,loc)
			//loc=locate(1,1,1)
			//while(NewLoc&&L in NewLoc:deal)
			//	sleep(10)
			//if(loc==locate(1,1,1))
			//	loc=L
			goto setloc
		if(loc&&!loc.Exit(src)){return 0}
		if(isturf(loc))
			if(ismob(M)&&abs(M.layer-layer)>2)
				return 0
		if(isturf(NewLoc))
			for(var/obj/furniture/container/CC in NewLoc)
				if(CC.GetFloor()==M.GetFloor())
					NewLoc=CC
					goto setloc
			for(var/map/f in NewLoc)
				if(!f.density&&M&&f.GetFloor()==M.GetFloor())
					NewLoc=f
					goto setloc
				else if(!M&&f.GetFloor()==GetFloor())
					NewLoc=f
					goto setloc
			if(istype(NewLoc,/turf/map)&&!NewLoc:density)
				if(M&&NewLoc.GetFloor()==M.GetFloor())
					goto setloc
				else if(!M&&NewLoc.GetFloor()==GetFloor())
					goto setloc
			return 0
		setloc
		if(istype(NewLoc,/map)||isturf(NewLoc))
			layer=(NewLoc:layer-initial(NewLoc:layer))+initial(layer)
			invisibility=NewLoc:invisibility+0.1 // What is this for?  It seems dangerous...
		var/done=0
		if(amnt&&stackable&&amnt<=amount)
			var/obj/G/O
			var/t=NewLoc
			if(istype(t,/map))
				t=NewLoc:loc
			for(var/obj/G/o in t)
				if(istype(o,type)&&o.evidence==evidence&&(o.GetFloor()==GetFloor()||ismob(t)||istype(t,/obj/furniture)||istype(t,/obj/G/container)))
					O=o
			if(O)
				Combine(O,amnt,0)
				O.amount+=amnt
				amount-=amnt
				Update_Suffix()
				O.Update_Suffix()

			else if(amnt<=amount&&NewLoc)
				if(istype(NewLoc,/map))
					O=new type(NewLoc.loc)
				else
					O=new type(NewLoc)
				var/f=GetFloor()
				if(ismob(loc)||istype(loc,/obj/furniture)||istype(loc,/obj/G/container))
					f=loc.GetFloor()
				else if(ismob(NewLoc)||istype(NewLoc,/obj/furniture)||istype(NewLoc,/obj/G/container))
					f=NewLoc.GetFloor()
				O.layer=initial(O.layer)+(6*(f-1))
				if(NewLoc&&!istype(NewLoc,/obj/G/container)&&!(NewLoc.z in exteriors))
					O.invisibility=f
				O.icon=icon
				O.pri_clr=pri_clr
				O.sec_clr=sec_clr
				O.ter_clr=ter_clr
				O.Light(O.loc.lighting)
				Combine(O,amnt,1)
				O.amount=amnt
				O.Update_Suffix()
				amount-=amnt
				Update_Suffix()

			if(ismob(NewLoc))
				NewLoc:UpdateInventory()
			if(ismob(loc))
				loc:UpdateInventory()
			if(amount<=0)
				Move(locate(1,1,1))
				spawn(1) del src
			done=1
		if(!done)
			if(ismob(NewLoc)||istype(NewLoc,/obj/furniture)||istype(NewLoc,/obj/G/container))
				layer=initial(layer)
				invisibility=1
			if(loc){loc:Exited(src)}
			if(istype(NewLoc,/map))
				loc=NewLoc:loc
			else
				loc=NewLoc
		// This line used to be last; hope it doesn't fuck things up up here.
		if(loc){loc:Entered(src,extra)}
		if(ismob(NewLoc))
			NewLoc:UpdateInventory()
		if(istype(M,/PC))
			M:UpdateInventory()
		if(ismob(OldLoc))
			OldLoc:UpdateInventory()
			OldLoc:RemQuickslot(src)
		if(istype(OldLoc,/obj/furniture))
			OldLoc:UpdateAppearance()
		if(istype(NewLoc,/obj/furniture))
			NewLoc:UpdateAppearance()
		if(istype(OldLoc,/obj/furniture)||istype(OldLoc,/obj/G/container))
			for(var/mob/m in range(1,OldLoc))
				if(m.container==OldLoc)
					m.UpdateContainer()
		else if(istype(OldLoc,/turf))
			for(var/mob/m in OldLoc)
				if(m.container==OldLoc)
					m.UpdateContainer()
		if(istype(NewLoc,/obj/furniture)||istype(NewLoc,/obj/G/container))
			for(var/mob/m in range(1,NewLoc))
				if(m.container==NewLoc)
					m.UpdateContainer()
				else if(m.container==src)
					m.SwapContainer()
		else if(istype(NewLoc,/map))
			NewLoc=NewLoc.loc
			for(var/mob/m in NewLoc)
				if(m.container==NewLoc)
					m.UpdateContainer()
				else if(!m.container&&m.GetFloor()==GetFloor())
					m.SwapContainer(NewLoc)
				else if(m.container==src)
					m.SwapContainer()
		else if(istype(NewLoc,/turf))
			for(var/mob/m in NewLoc)
				if(m.container==NewLoc)
					m.UpdateContainer()
				else if(!m.container&&m.GetFloor()==GetFloor())
					m.SwapContainer(NewLoc)
				else if(m.container==src)
					m.SwapContainer()

	New(L)
		..()
		/*if(owner)
			owner=locate(owner)
			if(owner)
				owner:misc["owns"]+=src*/
		if(gettable)
			LightInitialize("[initial(icon)]")
		if(stackable)
		//	Move(loc,,,amount)
			Update_Suffix()
		if(ismob(L))
			L:UpdateInventory()
	Del()
		var/atom/o=loc
		if(istype(o,/obj/furniture/table))
			for(var/v in o:tabletop)
				if(src in o:tabletop[v]){o:tabletop[v]-=src;break}
		if(gettable||istype(src,/obj/G/key))
			if(o)
				loc=locate(1,1,1)
		UpdateContainers(o,o) // was indented to loc=locate(1,1,1) level
		..()
	MouseDrop(over,Loc,nLoc,srccontrol,overcontrol,params)
		//if(!nLoc&&!istype(over,/HUD)){return 0}
		..()
		if(gettable)
			if(srccontrol=="D_trade.youroffer")
				usr:trade:Additem(usr,src,-1)
			if(istype(over,/def/pane))
				overcontrol="[over:desc].[lowertext(over:name)]"

			if(istype(src,/E)&&srccontrol=="D_inventory.inventory"&&overcontrol=="D_equipment.equipment")
				src:Equip(usr)
				return
			else if(istype(src,/E)&&overcontrol=="D_inventory.inventory"&&srccontrol=="D_equipment.equipment")
				src:Unequip(usr)
				return
			if(over&&istype(over,/HUD/quickslot)&&(src in usr.contents))
				over:addItem(src)
				return
			var/n

			// Prevents object movement if the player is in trade.
			if((src in usr.contents)&&usr.trade&&!findtext(overcontrol,"D_trade"))
				return 0

			// Get an amount if this object is stackable
			if(amount)
				if(!((src in usr.contents)&&(overcontrol=="D_inventory.inventory"||overcontrol=="D_equipment.equipment")&&!istype(over,/obj/G/container)))
					if(amount>1)
						n=round(input(usr,"Amount? (Max: [amount])","Amount?",(usr.lasttrans)?(usr.lasttrans):(amount)) as null|num)
					else
						n=1
					if(n<=0&&!findtext(overcontrol,"D_trade")){return 0}
					else if(n<=0&&findtext(overcontrol,"D_trade")){n=-1}
					if(n>amount){n=amount}
					if(n>MAXSTACK){n=MAXSTACK}
					usr.lasttrans=n
			// Remove item from a cart--this needs revision now
			if(usr:cart&&(src in usr:cart)&&overcontrol!="D_inventory.inventory")
				if(usr:trade)
					usr.trade:Additem((usr.trade:m1==usr)?(usr.trade:m1):(usr.trade:m2),src,-1)
				usr.cart:RemoveItem(src,n)
				return 1

			// Keep players from moving objects off of shop shelves and onto the floor
			if(istype(loc,/obj/furniture/container)&&loc:shop&&(overcontrol!="D_inventory.inventory"))
				return 0

			// Trade handling
			if(loc==usr&&findtext(overcontrol,"D_trade"))
				if((src in usr:trade:offer1)||(src in usr:trade:offer2))
					usr:trade:Additem(usr,src,-1)
				usr:trade:Additem(usr,src,n)
				return
			else if(ismob(over)&&(istype(over,/NPC)||over:client)&&over!=usr&&loc==usr&&get_dist(usr,over)<=1&&usr.GetFloor()==over:GetFloor())
				if(!usr:trade)
					new /obj/trade(usr,over,src,n)
					usr<<"<B>Trade requested of [over]."
				else if(istype(usr.trade,/obj/trade))
					usr:trade:Additem(usr,src,n)
				return
			else if(usr.trade)
				if(srccontrol=="D_trade.youroffer")
					usr:trade:Additem(usr,src,(n)?(-n):(-1))
				return

			// Find new loc
			var/atom/MoveTo
			var/extra
			if(((get_dist(src,usr)<2&&GetFloor()==usr:GetFloor()))||loc==usr||loc==usr:container)
				if(get_dist(nLoc,usr)<2)
					MoveTo=nLoc
				if(overcontrol=="D_container.container")
					if(usr:container)
						//if(istype(usr:container,/obj/furniture/table)||(istype(usr:container,/obj/furniture/container)&&usr:container:shop))
						// Can't move things onto shelves
						if(istype(usr:container,/obj/furniture/container)&&usr:container:shop)
							return 0
						else if(istype(usr:container,/obj/furniture/container)&&usr:container:allowedtypes)
							var/allowed=0
							for(var/v in usr:container:allowedtypes)
								if(istype(src,v))
									allowed=1
									break
							if(!allowed)
								return 0
						else if(istype(usr:container,/obj/G/container)&&usr:container:allowedtypes)
							var/allowed=0
							if(!usr:container:allowedtypes:len)
								allowed=1
							for(var/v in usr:container:allowedtypes)
								if(istype(src,v))
									allowed=1
									break
							if(!allowed)
								return 0
						// If over a tabletop
						if(istype(usr:container,/obj/furniture/table)&&(istype(over,/def/abstract/tablespace/Personal_Tablespace)||usr:container:FindObj(over)==usr:dir))
							extra=usr.dir
						MoveTo=usr:container
					else
						MoveTo=usr.loc
				if(overcontrol=="D_inventory.inventory")
					MoveTo=usr
					if(usr:container&&loc==usr:container&&istype(usr:container,/obj/furniture/container)&&usr:container:shop)
						//if(usr:cart&&usr:cart:owner!= [[ Return to this ]]
						if(!usr:cart||usr:cart:store!=usr:container:owner:tag)
							if(usr:cart){del usr:cart}
							usr:cart=new /HUD/trade/cart(usr:client,usr:container:owner)
						MoveTo=usr:cart
						//usr:cart:AddItem(src)
					else if(istype(over,/obj/G/container))
						MoveTo=over
				if(overcontrol=="D_map.map")
					MoveTo=usr.loc

			// Handle movement
			if(MoveTo)
				Move(MoveTo,usr,,n,extra)
				return


	/*Click(location,control,params)
		if(gettable&&usr)
			if((src in usr)||(usr.cart&&(src in usr.cart)))
				usr.HelpDisplay(name,desc,src)*/

