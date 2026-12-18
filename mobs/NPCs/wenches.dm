#define ASKTOPAY 20
NPC/proc/OweToBusiness(mob/M)
	var/amnt=-getRep(M,1)
	return amnt


NPC/servant/wench
	EventCycle(world_time)
		..()
		if(!queue.len)
			return
		var/a=queue[1]
		var/A=copytext(a,1,findtext(a,"_"))
		switch(A)
			if("Clean")
				var/mob/M=queue["[a]"]
				if(istype(M:container,/obj/furniture/table))
					for(var/obj/G/foodstuff/f in M:container:tabletop["[M:dir]"])
						M:container:tabletop["[M:dir]"]-=f
						del f
					for(var/obj/G/vessel/f in M:container:tabletop["[M:dir]"])
						M:container:tabletop["[M:dir]"]-=f
						del f
					for(var/obj/G/readable/menu/f in M:container:tabletop["[M:dir]"])
						M:container:tabletop["[M:dir]"]-=f
						del f
					M.UpdateContainer()
					response["[M:tag]"]="thanks"
				queue.Cut(1,2)
				return
			if("Clean Empty Drink")
				var/mob/M=queue["[a]"]
				if(istype(M:container,/obj/furniture/table))
					for(var/obj/G/vessel/f in M:container:tabletop["[M:dir]"])
						if(!f.amnt)
							M:container:tabletop["[M:dir]"]-=f
							del f
					M.UpdateContainer()
					response["[M:tag]"]="thanks"
				queue.Cut(1,2)
				return
			if("Clean Drink")
				var/mob/M=queue["[a]"]
				if(istype(M:container,/obj/furniture/table))
					for(var/obj/G/vessel/f in M:container:tabletop["[M:dir]"])
						M:container:tabletop["[M:dir]"]-=f
						del f
					M.UpdateContainer()
					response["[M:tag]"]="thanks"
				queue.Cut(1,2)
				return
			if("Clean Food")
				var/mob/M=queue["[a]"]
				if(istype(M:container,/obj/furniture/table))
					for(var/obj/G/foodstuff/food/f in M:container:tabletop["[M:dir]"])
						M:container:tabletop["[M:dir]"]-=f
						del f
					M.UpdateContainer()
					response["[M:tag]"]="thanks"
				queue.Cut(1,2)
				return
			if("Menu")
				var/list/P=queue["[a]"]
				for(var/mob/m in P)
					if(m:job=="wench"||!m:client)
						continue
					if(!m:container||!istype(m:container,/obj/furniture/table))
						continue
					var/obj/G/readable/menu/d = new(m:container,building)
					m:container:tabletop["[m:dir]"]+=d
					Emote("hands %name a menu.",m)
					response["[m:tag]"]="thanks"
					m.UpdateContainer()
				queue.Cut(1,2)
				return
			if("Tab")
				var/list/P=queue["[a]"]
				var/mob/M=P[1]
				var/mob/m=P[2]
				if(!ismob(m)||!ismob(M)) return
				if(trade&&locate(/HUD/trade/tab) in trade)
					Say("Please finish dealing with this account first, [referPerson(M)].")
					queue.Cut(1,2)
					return
				var/amnt=OweToBusiness(m)
				if(m==M)
					if(amnt>0)
						Say("You owe [amnt] Torins.")
					else
						Say("[pick("You don't owe us anything right now","Your balance is fine")], but you can pay \
							extra in advance if you like.")
				else
					if(amnt>0)
						Say("[m] owes [amnt] Torins.")
					else
						Say("[pick("[m] doesn't owe us anything right now","[m]'s balance is fine")], but you can pay \
							extra in advance for them if you like.")
				if(!trade)
					new /obj/trade(src,M)
				var/HUD/trade/tab/t=new(trade)
				t.name="[m]'s tab"
				t.whose=m
				t.amount=amnt
				if(t.amount<0) t.amount=0
				trade:Additem(src,t,t.amount)
				queue.Cut(1,2)
				response["[M.tag]"]="thanks"
				response["[m.tag]"]="thanks"
				return
			if("Beverage")
				var/list/l=queue["[a]"]
				if(!l||!l.len||!l[1])
					queue.Cut(1,2)
					return
				var/v=l[1]
				var/mob/m=l[2]
				var/mob/M=l[3]
				var/price=0
				if(!istype(m:container,/obj/furniture/table))
					if(m==M){Say("Please have a seat first.")}
					else{Say("[m] needs to have a seat.")}
					queue.Cut(1,2)
					return
				var/obj/G/vessel/served=0
				for(var/obj/G/vessel/d in m:container:tabletop["[m:dir]"])
					if(!d:amnt&&d.type==l[5]&&d:lastcontained)
						if(v=="refill")
							v=d:lastcontained:name
							l[4]=building:rep["_beverages"][v]
						m<<"[src] fills your [d:name] with [v]."
						realview(3,m)-m<<"[src] fills [m]'s [d.name] with [v]."
						d:Fill(v)
						served=d
						m.UpdateContainer()
						break
				if(!served)
					for(var/obj/G/vessel/d in m:container:tabletop["0"])
						if(!d:amnt&&d.type==l[5])
							if(v=="refill"&&d:lastcontained)
								v=d:lastcontained:name
								l[4]=building:rep["_beverages"][v]
							m<<"[src] fills your [d:name] with [v]."
							realview(3,m)-m<<"[src] fills [m]'s [d.name] with [v]."
							d:Fill(v)
							served=d
							m.UpdateContainer()
							break
				if(!served&&!(FindInText(a,"refill")))
					if(istype(m:container,/obj/furniture/table))
						var/list/q=m:container:tabletop["[m:dir]"]
						if(q.len>=4)
							if(m==M){Say("You already have too much stuff.")}
							else{Say("[m] has too much stuff already.")}
							queue.Cut(1,2)
							return
					var/TT=l[5]
					var/obj/G/vessel/d=new TT(m:container)
					served=d
					m:container:tabletop["[m:dir]"]+=d
					price+=d:worth
					d:Fill(v)
					Emote("sets a [d.name] of [v] in front of %name.",m)
					m.UpdateContainer()
				if(!served)
					// Nothing to refill
					Say(pick("Refill what, exactly?","You don't need a refill, [referPerson(M)]",\
						"You don't have anything that needs refilling.","Huh?"))
					queue.Cut(1,2)
					return

				var/def/liquid/ll=locate("liquid_[v]")
				if(ll&&served)
					addRep(M,(-round((ll.value+l[4])*((served.maxamnt+5)/10)+price)),1)
				response["[M.tag]"]="thanks"
				response["[m.tag]"]="thanks"
				queue.Cut(1,2)

				return

			if("Food")
				var/list/l=queue["[a]"]
				if(!l||!l.len||!l[1])
					queue.Cut(1,2)
					return
				var/v=l[1]
				var/mob/m=l[2]
				var/mob/M=l[3]
				if(!istype(m:container,/obj/furniture/table))
					if(m==M){Say("Please have a seat first.")}
					else{Say("[m] needs to have a seat.")}
					queue.Cut(1,2)
					return
				else if(istype(m:container,/obj/furniture/table))
					var/list/q=m:container:tabletop["[m:dir]"]
					if(q.len>=4)
						if(m==M){Say("You already have too much stuff.")}
						else{Say("[m] has too much stuff already.")}
						queue.Cut(1,2)
						return
				var/obj/G/foodstuff/food/d
				switch(v)
					if("turkey dinner")
						d=new /obj/G/foodstuff/food/turkey_dinner(m:container)
					if("cheese")
						d=new /obj/G/foodstuff/food/cheese(m:container)
					if("apple")
						d=new /obj/G/foodstuff/food/apple(m:container)
					if("fowl")
						d=new /obj/G/foodstuff/food/fowl(m:container)
					if("mutton")
						d=new /obj/G/foodstuff/food/mutton(m:container)
					if("grapes")
						d=new /obj/G/foodstuff/food/grapes(m:container)
				if(d)
					m:container:tabletop["[m:dir]"]+=d
					Emote("sets %pos [v] in front of %him.",m)
					addRep(M,-l[4],1)
					response["[M.tag]"]="thanks"
					response["[m.tag]"]="thanks"
					m.UpdateContainer()
				queue.Cut(1,2)
				return

NPC/servant/wench/dialogue(mob/M,msg,lang)
	if(wordfinder(msg,"Menu"))
		var/list/P=referppl(msg,M.speech["volume"],M)
		if(P:len)
			for(var/V in wordmatrix["Me"]){if(findtext(msg,V)){P+=M;break}}
		else
			for(var/V in wordmatrix["Round Of"]){if(findtext(msg,V)){P=realview(0,M);break}}
		if(!P.len)
			P+=M
		phrase("As You Wish",M,1,1)
		for(var/mob/m in P)
			queue.Add(list("Move [M][rand(1,1000)]"=m))
			queue.Add(list("Menu_[M][rand(1,1000)]"=list(m)))
		response["[M.tag]"]="thanks"
		return
	if(wordfinder(msg,"How Much"))
		for(var/V in wordmatrix["Drinks"])
			if(findtext(msg,V))
				var/list/l=building:rep["_beverages"]
				var/def/liquid/ll=locate("liquid_[V]")
				if(ckey(V) in l && ll)
					Say("[uppertext(copytext(ckey(V),1,2))][copytext(ckey(V),2,)] [pick("will cost you",\
					"will set you back","will run you","costs","sells for")] [ll.value + l["[ckey(V)]"]] Torins.")
					return
		for(var/V in wordmatrix["Foods"])
			if(findtext(msg,V))
				var/list/l=building:rep["_foods"]
				if(ckey(V) in l)
					Say("[uppertext(copytext(ckey(V),1,2))][copytext(ckey(V),2,)] [pick("will cost you",\
					"will set you back","will run you","costs","sells for")] [l["[ckey(V)]"]] Torins.")
					return
		if(wordfinder(msg,"Owe"))
			var/P=referppl(msg,M.speech["volume"],M)
			var/mob/m=M
			if(P:len)
				m=P[1]
			var/amnt=OweToBusiness(m)
			if(amnt>0)
				if(m==M)
					Say("You owe [amnt] Torins.")
				else
					Say("[m] owes [amnt] Torins.")
			else
				if(m==M)
					Say("You don't owe anything at the moment.")
				else
					Say("[m] doesn't owe anything at the moment.")
	if(wordfinder(msg,"Pay")||(wordfinder(msg,"Get It")&&wordfinder(msg,"Owe"))||(trade&&(trade:m1==M||trade:m2==M)))
		//if(wordfinder(msg,"Owe"))
		if(trade&&!(M in list(trade:m1,trade:m2)))
			Say("I'm dealing with someone else's account right now, [referPerson(M)]; hold on a minute.")
			return
		var/list/P=referppl(msg,M.speech["volume"],M)
		var/mob/m=M
		if(P:len>1)
			Say("Only deal with one account at a time, please, [referPerson(M)].")
		else if(P:len)
			m=P[1]
		if(m==src)
			m=M
		queue.Add(list("Move [M][rand(1,1000)]"=M))
		queue.Add(list("Tab_[M][rand(1,1000)]"=list(M,m)))
	if(wordfinder(msg,"Leave"))
		phrase("As You Wish",M,1,1)
		queue.Add(list("Move [rand(1,1000)]"=misc["saveobj"]))
		del M:focus
		return
	if(wordfinder(msg,"Come"))
		Say(pick("What can I get for you?","Whatcha want?","What would you like?","Need something?"))
		queue.Add(list("Move [M][rand(1,1000)]"=M))
		return
	if(wordfinder(msg,"Clean Up")&&!wordfinder(msg,"Get It"))
		var/list/P=referppl(msg,M.speech["volume"],M)
		if(P.len&&P[1]!=src&&P[1]!=M)
			Say("I think [P[1]] can tell me when \he's done.")
		else if(istype(M:container,/obj/furniture/table)&&M:container:contents.len)
			phrase("As You Wish",M,1,1)
			queue.Add(list("Move [M][rand(1,1000)]"=M))
			if(wordfinder(msg,"Food"))
				queue.Add(list("Clean Food_[M][rand(1,1000)]"=M))
			if(wordfinder(msg,"Drink"))
				if(wordfinder(msg,"Empty"))
					queue.Add(list("Clean Empty Drink_[M][rand(1,1000)]"=M))
				else
					queue.Add(list("Clean Drink_[M][rand(1,1000)]"=M))
			else
				queue.Add(list("Clean_[M][rand(1,1000)]"=M))
			return
		else
			Say("Clean up what, [referPerson(M)]?")
		return
	var/ret=0
	var/bigstring
	for(var/v in (wordmatrix["Drinks"]+wordmatrix["Foods"]))
		if(FindInText(msg,v))
			if(FindInText(bigstring,v))
				// Something else containing this name was found; ignore this item.
				continue
			bigstring="[bigstring] [v] "
			if(actions.len<=1&&building)
				var/list/l=(building:rep["_beverages"]+building:rep["_foods"])
				// This bit will properly organize the word or phrase so it looks "right"
				v=fixText(v)
				if(v in l)
					var/list/P=referppl(msg,M.speech["volume"],M)
					if(P:len&&!(M in P))
						for(var/V in wordmatrix["Me"]){if(findtext(msg,V)){P+=M;break}}
					else
						for(var/V in wordmatrix["Round Of"]){if(findtext(msg,V)){P=realview(0,M);break}}
					if(!P.len)
						P+=M
					if(OweToBusiness(M)<ASKTOPAY)
						for(var/mob/m in P)
							if(m:job=="wench")
								continue
							if(!istype(m:container,/obj/furniture/table))
								if(m==M){Say("Please have a seat first.")}
								else{Say("[m] needs to have a seat.")}
								continue
							else
								var/containertype=/obj/G/vessel/mug
								if(FindInText(msg," bottle"))
									containertype=/obj/G/vessel/bottle
								else if(FindInText(msg," pitcher"))
									containertype=/obj/G/vessel/pitcher

								queue.Add(list("Move [m][rand(1,1000)]"=m))
								if(v in building:rep["_beverages"])
									queue.Add(list("Beverage_[M][m][v][rand(1,1000)]"=list(v,m,M,l[v],containertype)))
								else
									queue.Add(list("Food_[M][m][v][rand(1,1000)]"=list(v,m,M,l[v])))
						response["[M:tag]"]="thanks"
						//return
					else
						Say("No more [v] for you 'til you've paid up.")
						return
				else
					Say("We don't serve [v] here.")
					return
			else if(!M:tmpmisc["sitting"])
				Say("Please take a seat first.")
				return
			ret=1
	if(ret) return
	if(wordfinder(msg,"Refill"))
		if(actions.len<=1&&building)
			var/list/P=referppl(msg,M.speech["volume"],M)
			if(P:len&&!(M in P))
				for(var/V in wordmatrix["Me"]){if(findtext(msg,V)){P+=M;break}}
			else
				for(var/V in wordmatrix["Round Of"]){if(findtext(msg,V)){P=realview(0,M);break}}
			if(!P.len)
				P+=M
			if(OweToBusiness(M)<ASKTOPAY)
				for(var/mob/m in P)
					if(m:job=="wench")
						continue
					if(!istype(m:container,/obj/furniture/table))
						if(m==M){Say("Please have a seat first.")}
						else{Say("[m] needs to have a seat.")}
						continue
					else if(istype(m:container,/obj/furniture/table))
						// Check if there's a mug and it is empty
						var/containertype=/obj/G/vessel/mug
						if(FindInText(msg," bottle"))
							containertype=/obj/G/vessel/bottle
						else if(FindInText(msg," pitcher"))
							containertype=/obj/G/vessel/pitcher
						queue.Add(list("Move [m][rand(1,1000)]"=m))
						queue.Add(list("Beverage_[M][m]refill[rand(1,1000)]"=list("refill",m,M,0,containertype)))
				response["[M:tag]"]="thanks"
				return
			else
				Say("No more refills for you 'til you've paid up.")
				return
		else if(!M:tmpmisc["sitting"])
			Say("Please take a seat first.")
			return
	..()
