PC
	icon='human.dmi'
	race="Human"
	pixel_step_size=4
	//animate_movement=0
	parent_type=/mob/Humanoid
	proc/Join()
	proc/Leave()
	misc=list("languages"=list("Common"),"savex"=1,"savey"=1)
	Logout()
		if(map||ckey)
			for(var/PC/PC in world)
				if(PC.ownerkey==ownerkey&&PC!=src)
					del PC
		if(map)
			ClearInUse(world.name)
			if(trade)
				if(istype(trade,/obj/trade))
					trade:Cancel()
				else
					del trade
			if(tmpmisc["sitting"])
				var/obj/o=tmpmisc["sitting"]
				o:seating=null
				tmpmisc["sitting"]=null
				pixel_x=0
				pixel_y=0
				density=1
				del reflection
				layer=round(layer)
				Move(get_step(src,2))
				//usr:animate_movement=2
			if(tmpmisc["fishing"])
				del tmpmisc["fishing"]
			for(var/obj/G/readable/menu/mm in src){del mm}
			for(var/map/room/r in world)
				if(r.renting==src)
					r.renting=null
			for(var/E/light/l in src)
				if(l.equipped)
					l.Unequip(src,0)
			for(var/def/status/SE in statuses)
				del SE
			if(tmpmisc["Ingredients"])
				del tmpmisc["Ingredients"]
			//if(misc["JailTime"])
			//	CrimeManager.UnJail(src,misc["JailedBy"],1)
			del focus
			del cart
			del Path
			del reflection
			container=null
			//technique=null
			trade=null
			//overlays=null
			for(var/Social/Party_Invite/PI)
				if(PI.invited==src||(PI.party&&PI.party.leader==src))
					del PI
			if(party)
				party.RemMember(src)
				UpdateParty()
				for(var/mob/login/MM in world)
					if(MM.key==key)
						MM.UpdateParty()
			OverlapCircle(loc,null,GetFloor(),0)
			Leave()
			//if(!OfflineMode) Save()
			del src

	Read()
		..()
		if("technique" in skills)
			skills["technique"]=null
		spawn() LightInitialize()
		ArmorCalc()
		AddCombatSkill(NumToWeight["[getAW()]"])
		for(var/E/E in src)
			if(istype(E,/E/clothes)&&E.icon_state==E:icon_state2)
				var/list/l[]=new /list()
				l=E:wornon.Copy()
				E:wornon=new /list()
				for(var/v in E:wornon2){E:wornon+=v}
				E:wornon2=l.Copy()
			if(istype(E,/E/pauldrons))
				if(E:icon_state=="[initial(E:icon_state)]l")
					E:wornon=list("lshoulder")
				else if(E:icon_state=="[initial(E:icon_state)]r")
					E:wornon=list("rshoulder")
				else if(E:icon_state==initial(E:icon_state))
					E:wornon=list("lshoulder","rshoulder")
			if(istype(E,/E/handwear))
				if(E:icon_state=="[initial(E:icon_state)]l")
					E:wornon=list("lglove")
				else if(E:icon_state=="[initial(E:icon_state)]r")
					E:wornon=list("rglove")
				else if(E:icon_state==initial(E:icon_state))
					E:wornon=list("lglove","rglove")
			if(E.equipped)
				E.Unequip(src,0,1)
				E.Equip(src,0)
		tag="[ckey];[name]"
		Adjust()
	Login()
		if(client&&client.titlescreen>0)
			see_invisible=101
			return 1
		if(client&&client.titlescreen==-1)
			see_invisible=101
			StartCreation()
			return 1
		if(!host){host=src}
		sight &= ~SEE_MOBS
		mouse_opacity=1
		//technique=locate("tech[misc["technique"]]")
		new /HUD/skillgame/handler(client)
		for(var/vv=1 to 5) new /HUD/queue(client,vv)
		new /HUD/cooldown(client)
		for(var/obj/G/key/k in src){del k}
		var/obj/G/gold/G=locate(/obj/G/gold) in src
		if(G)
			G.Update_Suffix()
		//client.view=8//client.settings["screen"]
		ownerkey=ckey
		for(var/PC/PC in world)
			if(PC.ownerkey==ckey&&PC!=src)
				del PC

		RegisterInUse(world.name)

		// Join displays log in messages and such
		Join()

		// Find the map they're on.
		SetMap()
		new /HUD/dithercontroller(client)

		if(z in exteriors)
			client.perspective=MOB_PERSPECTIVE|EDGE_PERSPECTIVE
		else
			client.perspective=MOB_PERSPECTIVE
		dir=tmpdir
		loc.Entered(src)
		Soundset()
		Adjust()
		AddHUD(client)
		UpdateReflection()
		UpdateInventory()
		UpdateEquipment()
		UpdateStats()
		UpdateParty()
		UpdateCombat()
		UpdateWeather()
		if(BackgroundControl)
			BackgroundControl.AddHUD(src)
		if(!("health" in misc)||misc["health"]>maxHealth())
			misc["health"]=maxHealth()
		if(!("stamina" in misc)||misc["stamina"]>maxStamina())
			misc["stamina"]=maxStamina()
		if(!("composure" in misc))
			misc["composure"]=50
		if(!("balance" in misc))
			misc["balance"]=50
		if(!("stealth" in misc))
			misc["stealth"]=75
		updateHealth()
		updateStamina()
		updateComposure()
		updateBalance()
		updateStealth()
		SetupMarkers()
		TipText("Welcome!")
		see_invisible=GetFloor()
		if(!(z in exteriors))
			invisibility = GetFloor()

		//skills=BubbleSort(skills)
		UpdateSkills()
		UpdateCrafting("none")
		drunkCheck()
		GroundCheck()
		CrimeManager.GetIfWanted(src)
		for(var/E/light/L in src)
			if(L.equipped)
				LightCircle(src,L.intensity,L.increment,GetFloor(),L.sec_clr)
		OverlapCircle(null,loc,0,GetFloor())
		if(misc["JailTime"]>0)
			CrimeManager.Jail(src,misc["JailedBy"],misc["JailTime"])
	verb/language()
		var/list/l=misc["languages"]
		if(l.len>1)
			var/newl=input("What language do you want to speak?","Lanuage","Common") as null|anything in misc["languages"]
			if(newl)
				speech["speaking"]=newl
				src<<"You are now speaking [speech["speaking"]]."
		else
			src<<"You only know [l[1]]!"


