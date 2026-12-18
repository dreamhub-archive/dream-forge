HUD/skillgame
	layer=101
	name=""
	var/HUD/parent
	icon='minigame.dmi'
	New(client/C,p)
		C:screen+=src
		if(p)
			parent=p
		owner=C
	proc
		Reset(game)
			icon_state=initial(icon_state)
			overlays=null
			invisibility=1
		Off()
			invisibility=101
		ChangeOverlay(state)
			overlays=null
			if (isicon(state))
				overlays+=state
			else if(state)
				overlays+=icon(icon,state)

	handler
		var/list/HUD/skillgame/element=list()
		var/list/elements=list()
		var/mode=""
		var/list/modes[]=list(\
			"fishing"=list(/HUD/skillgame/meter/balance),\
			"harvesting"=list(/HUD/skillgame/meter/progress),\
			"drunk"=list()\
			)
		var/lasttime=0
		var/number=0
		var/threshold=0
		var/metertype="balance"
		var/PC/player
		New(client/C)
			..()
			C.game=src
			player=C.mob
			GameController.AddReceiver(src)
			element["1"]=new /HUD/skillgame/arrow/north(C,src)
			element["2"]=new /HUD/skillgame/arrow/south(C,src)
			element["4"]=new /HUD/skillgame/arrow/east(C,src)
			element["8"]=new /HUD/skillgame/arrow/west(C,src)
			element["balance"]=new /HUD/skillgame/meter/balance(C,src)
			element["progress"]=new /HUD/skillgame/meter/progress(C,src)
			elements+=element["1"]
			elements+=element["2"]
			elements+=element["4"]
			elements+=element["8"]
			elements+=element["balance"]
			elements+=element["progress"]
			for(var/HUD/h in elements)
				if(!istype(h,/HUD/skillgame/arrow))
					h.invisibility=101
		EventCycle(world_time)
			if(!(world_time%5)&&player) // This was %3 for a while
				if(player:tmpmisc["fishing"])
					if(mode!="fishing")
						GameStart("fishing")
				else if (player:tmpmisc["harvesting"])
					if (mode != "harvesting")
						GameStart("harvesting")
				else if(player:tmpmisc["drunk"]>=IntoxLevels["Tipsy"])
					if(mode=="") // Drunk mini-game is last in line
						GameStart("drunk")
					else if(mode!="drunk")
						GameEnd(mode)
				else if(mode)
					GameEnd(mode) // No game, so clear it out.

				// Game-specific handling
				switch(mode)
					if("fishing")
						if(player.tmpmisc["fishing"])
							var/obj/fx/lure/l=player.tmpmisc["fishing"]
							var/HUD/skillgame/meter/m=element["[metertype]"]
							if(l.fish)
								var/amt=round((l.fish.size-player.getSkillLevel("Fishing"))/2) // based on size of fish vs. skill of fisherman
								if(amt<1) amt=1
								if(!number)
									number+=pick(-amt,amt)
								else
									number=number>0?(number+amt):(number-amt)
								if(abs(number)>threshold)
									// Lose fish.
									player<<"You've lost the fish!"
									var/amnt=round(l.fish.size-(player.getSkillLevel("Fishing")*2))
									if(amnt>0)
										player:incSkill("Fishing",amnt,300)
									del l.fish
									number=0
									m.overlays=null
								m.icon_state="[round(number/threshold,0.076)]"
							else
								// Probability of getting a fish on the line.
								// Add possibility of "nibble"
								var/odds=((player.getSkillLevel("Fishing")+1)*2+(-8+get_dist(player,l)))
								if(get_dist(player,l)<2)
									odds=0
								if(!(world.time%3)&&(rand(1,100)<=odds))
									var/t=pick((typesof(/obj/G/raw/fish)-/obj/G/raw/fish)) // Filter by region later.
									player<<"You feel a tug on the line!"
									number=0
									l.fish=new t(src,player,7-get_dist(player,l))
									m.overlays=null
									//m.overlays+=icon(icon,"bite")
					if ("harvesting")
						if (player.tmpmisc["harvesting"])
							var/obj/plant/pp = player.tmpmisc["harvesting"]
							var/HUD/skillgame/meter/mm = element["[metertype]"]
							var/threshold = 40 - player.getSkillLevel("Agriculture")*3
							if (pp.bounty > threshold)
								if (world_time > lasttime)
									HarvestScramble()
									pp.bounty -= 5
									if(istype(pp,/obj/plant/tree))
										pp:UpdateFoliage()
								mm.icon_state="[round((pp.bounty - threshold) / (100 - threshold), 0.037)]"
							else
								player << "You can find nothing more of value."
								GameEnd("harvesting")

					if("drunk")
						if(world_time>lasttime&&player.misc["intoxication"]>0)
							lasttime=world_time+300*((player.getSkillLevel("MithAlc")+1)*5/(player.misc["intoxication"]))
							var/HUD/skillgame/arrow/a1=element["1"]
							var/HUD/skillgame/arrow/a2=element["2"]
							var/HUD/skillgame/arrow/a4=element["4"]
							var/HUD/skillgame/arrow/a8=element["8"]
							var/list/dirs[]=list(1,2,4,8)
							a1.value=pick(dirs)
							a1.ChangeOverlay("[a1.value]")
							dirs-=a1.value
							a2.value=pick(dirs)
							a2.ChangeOverlay("[a2.value]")
							dirs-=a2.value
							a4.value=pick(dirs)
							a4.ChangeOverlay("[a4.value]")
							dirs-=a4.value
							a8.value=pick(dirs)
							a8.ChangeOverlay("[a8.value]")


		proc
			LightArrow(d,b)
				var/HUD/skillgame/arrow=element["[d]"]
				flick("[b]",arrow)

			GameStart(game)
				GameEnd()
				mode=game
				number=0
				threshold=0
				lasttime = 0
				player.tmpmisc["skillgame"] = game

				// New game; add the elements we need.
				for(var/HUD/skillgame/h in elements)
					if(h.type in modes[game])
						// Reset elements
						h.Reset(game)
				switch(game)
					if("fishing")
						var/HUD/skillgame/arrow/a1=element["1"]
						var/HUD/skillgame/arrow/a2=element["2"]
						var/HUD/skillgame/arrow/a4=element["4"]
						var/HUD/skillgame/arrow/a8=element["8"]
						a1.overlays+=icon(icon,"reel")
						a2.overlays+=icon(icon,"quit")
						a4.overlays+=icon(icon,"pull")
						a8.overlays+=icon(icon,"pull")
						metertype="balance"
						threshold=30+player.getSkillLevel("Fishing")*5
					if ("harvesting")
						var/HUD/skillgame/arrow/aa=element["2"]
						aa.overlays+=icon(icon,"quit")
						metertype="progress"
					if ("drunk")
						player.tmpmisc["skillgame"] = null
			GameEnd(game)
				mode=""
				lasttime=0
				player.tmpmisc["skillgame"] = null
				for(var/HUD/skillgame/h in elements)
					h.Off(game)
				switch(game)
					if ("harvesting")
						player.tmpmisc["harvesting"] = null

			PressDir(d)
				var/HUD/skillgame/arrow/arrow=element["[d]"]
				switch(mode)
					if("fishing")
						if(world.time<lasttime+2) return 0
						flick("flash4",arrow)
						var/obj/fx/lure/l=player.tmpmisc["fishing"]
						if(!l)
							return d
						switch(d)
							if(1)
								if(l)
									l.setDir(player)

									if(locate(/map/natural/water) in get_step(l,l.dir))
										l.loc=get_step(l,l.dir)
										if(l.fish)
											number=round(number*(2-0.1*player.getSkillLevel("Fishing")))
									else
										if(l.fish)
											player<<"You caught a [l.fish.size] inch [l.fish.name]!"
											if(!player.misc["fishcaught"])
												player.misc["fishcaught"]=new /list()
											if(!(l.fish.name in player.misc["fishcaught"]))
												player.misc["fishcaught"]+=l.fish.name
											if(!length(fishtypes-player.misc["fishcaught"]))
												setMedal("Gotta Catch 'Em All!", ,player)
											player:incSkill("Fishing",round(l.fish.size)*2)
											l.fish.Move(player,player,,1)
										del l

							if(4)
								// If there's a fish, do this line.
								if(l&&l.fish)
									number+=5
							if(8)
								// If there's a fish, do this line.
								if(l&&l.fish)
									number-=5
							if(2)
								// Break out of fishing mode if no fish is on the line.
								if(l&&!l.fish)
									del l
						lasttime=world.time
						d=0
					if ("harvesting")
						if(world.time + 50 + (player.getSkillLevel("Agriculture")*10) < lasttime + 5) return 0
						if(d == 2)
							// Break out of harvesting mode
							player.tmpmisc["harvesting"] = null
						else if (istype(arrow.value,/obj/G/raw/ingredient))
							var/obj/plant/pp = player.tmpmisc["harvesting"]
							if (pp)
								var/obj/G/raw/ingredient/part = arrow.value
								var/amnt = max(1,round(1+(rand(0,10)+player.getSkillLevel("Agriculture")-part.rarity)*0.1))
								if (amnt > 0)
									amnt = min(amnt, round(pp.bounty/amnt*part.rarity))
									pp.bounty -= amnt*part.rarity
									var/obj/G/raw/ingredient/newpart = new part.type(pp)
									newpart.amount = amnt
									newpart.Move(player,,,amnt)
									player<<"You found [amnt] [newpart.name]\s!"
									if (istype(newpart, /obj/G/raw/ingredient/plant))
										player.incSkill("Herblaw",part.rarity * 0.5,800)
									if (istype(newpart, /obj/G/raw/ingredient/bug))
										player.incSkill("Bug Lore",part.rarity * 0.5,800)
									if(istype(pp,/obj/plant/tree))
										pp:UpdateFoliage()
						HarvestScramble()
						return 0
					if("drunk")
						flick("flash4",arrow)
						d=arrow.value
				return d
			HarvestScramble()
				if (mode == "harvesting" && player && player.tmpmisc["harvesting"])
					var/obj/plant/pp = player.tmpmisc["harvesting"]
					lasttime = world.time + 50 + (player.getSkillLevel("Agriculture")*10)
					var/list/itemweights[]=list()
					for (var/jj in pp.products)
						var/obj/G/raw/ingredient/ii = locate(jj)
						if(!ii)
							ii = new jj(locate(1,1,1))
						if(ii)
							if (istype(ii, /obj/G/raw/ingredient/plant))
								itemweights["[ii.type]"] = (6- ii.rarity) * (10 - player.getSkillLevel("Herblaw"))
							if (istype(ii, /obj/G/raw/ingredient/bug))
								itemweights["[ii.type]"] = (6- ii.rarity) * (10 - player.getSkillLevel("Bug Lore"))
					for(var/xx in list(1, 4, 8))
						var/HUD/skillgame/arrow/aa = element["[xx]"]
						if (prob(33 + player:getSkillLevel("Agriculture") * 5))
							aa.value = locate(text2path(pickweight(itemweights)))
							if (aa.value)
								aa.ChangeOverlay(icon(aa.value:icon,aa.value:icon_state))
							else
								aa.value = null
								aa.ChangeOverlay("x")
						else
							aa.value = null
							aa.ChangeOverlay("x")





HUD/skillgame/arrow
	icon_state="arrow"
	Off()
		ChangeOverlay()
	var/value=0
	mouse_opacity=2
	Click()
		if(usr.client)
			usr.client.DirHandler(dir)
	north{screen_loc="EAST-1,SOUTH+2:-4";New(){..();dir=1}}
	south{screen_loc="EAST-1,SOUTH:3";New(){..();dir=2}}
	east{screen_loc="EAST:-3,SOUTH+1";New(){..();dir=4}}
	west{screen_loc="EAST-2:4,SOUTH+1";New(){..();dir=8}}
HUD/skillgame/meter
	balance
		icon='balancemeter.dmi'
		icon_state="0"
		screen_loc="EAST-1,SOUTH+1"
	progress
		icon='progressmeter.dmi'
		icon_state="0"
		screen_loc="EAST-1,SOUTH+1"

