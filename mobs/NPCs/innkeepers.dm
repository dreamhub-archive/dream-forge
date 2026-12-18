#define ASKTOPAY 20
NPC/innkeeper
	job="innkeeper"
	New()
		..()
		tmpmisc["onduty"]=1
	EventCycle()
		..()
		if(!queue.len)
			return
		var/a=queue[1]
		var/A=copytext(a,1,findtext(a,"_"))
		switch(A)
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
						Say("You owe [amnt] Torin\s.")
					else
						Say("[pick("You don't owe us anything right now","Your balance is fine")], but you can pay \
							extra in advance if you like.")
				else
					if(amnt>0)
						Say("[m] owes [amnt] Torin\s.")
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

	dialogue(mob/M,msg,lang)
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
						Say("[capitalize(ckey(V))] [pick("will cost you",\
						"will set you back","will run you","costs","sells for")] [l["[ckey(V)]"]] Torin\s.")
						return
			if(wordfinder(msg,"Owe"))
				var/P=referppl(msg,M.speech["volume"],M)
				var/mob/m=M
				if(P:len)
					m=P[1]
				var/amnt=OweToBusiness(m)
				if(amnt>0)
					if(m==M)
						Say("You owe [amnt] Torin\s.")
					else
						Say("[m] owes [amnt] Torin\s.")
				else
					if(m==M)
						Say("You don't owe anything at the moment.")
					else
						Say("[m] doesn't owe anything at the moment.")
		if(wordfinder(msg,"Check Out"))
			var/list/rooms[]=list()
			for(var/map/room/r in building:rep["_rooms"])
				if(r.renting==M)
					rooms+=r.tag
			var/V=FindBest(msg,rooms)
			var/map/room/R=locate(V)
			if(R)
				R.renting=null
				var/obj/G/key/K=(locate("[R.tag] key") in M)
				if(K)
					del K
				Emote("takes the key to [R] from %name.",M)
				Say("I hope you enjoyed your stay, [M].")
			else if(rooms)
				for(var/map/room/r in building:rep["_rooms"])
					if(r.renting==M)
						r.renting=null
						var/obj/G/key/K=(locate("[r.tag] key") in M)
						if(K)
							del K
						if(rooms.len==1)
							Emote("takes the key to [r.tag] from %name.",M)
							Say("I hope you enjoyed your stay, [referPerson(M)].")
							response["[M.tag]"]="thanks"
							return 2
				if(rooms.len>1)
					Emote("takes all of %pos room keys.",M)
					Say("I hope you enjoyed your stay, [referPerson(M)].")
					response["[M.tag]"]="thanks"
					return 2
			else
				Say("Check out of what?")

		if(wordfinder(msg,"Vacancy"))
			var/V
			for(var/map/room/r in building:rep["_rooms"])
				if(findtext(msg,r.kind))
					V=r.kind
					break
			var/list/Rooms[]=list()
			for(var/map/room/r in building:rep["_rooms"])
				if(!Rooms[r.kind]) Rooms[r.kind]=0
				if(!r.renting)
					Rooms[r.kind]++
			if(!V)
				var/phrase
				var/n
				for(var/v in Rooms)
					n++
					if(n==1)
						phrase+="[Rooms[v]] [v]\s"
					else if(n==Rooms.len&&n>2)
						phrase+=", and [Rooms[v]] [v]\s"
					else if(n==Rooms.len)
						phrase+=" and [Rooms[v]] [v]\s"
					else
						phrase+=", [Rooms[v]] [v]\s"
				Say("We have [phrase] available.")
				response["[M.tag]"]="thanks"
				return 2
			else
				if(Rooms[V]>0)
					Say("We have [Rooms[V]] [V]\s available.")
					response["[M.tag]"]="thanks"
					return 2
				else
					Say("I'm afraid we don't have any [V]s available.")

		if(wordfinder(msg,"Pay")||(wordfinder(msg,"Get It")&&wordfinder(msg,"Owe"))||(trade&&(trade:m1==M||trade:m2==M)))
			//if(wordfinder(msg,"Owe"))
			if(get_dist(src,M)>1)
				Say("Come over here and we'll settle the tab.")
				return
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
			queue.Add(list("Tab_[M][rand(1,1000)]"=list(M,m)))
		if(wordfinder(msg,"Get It")||response["[M.tag]"]=="typeofroom")
			if(findtext(msg,"room"))
				msg+=" bedroom "
			var/list/rooms[]=list()
			for(var/map/room/r in building:rep["_rooms"])
				rooms+=r.kind
			var/V=FindBest(msg,rooms)
			rooms=new /list()
			for(var/map/room/r in building:rep["_rooms"])
				if(r.kind==V)
					rooms+=r.tag
			V=FindBest(msg,rooms)
			var/map/room/F=locate(V)
			var/map/room/R
			if(F&&!F:renting)
				R=F
			if(!R)
				for(var/r in rooms)
					R=locate(r)
					if(!R.renting)
						break
					R=null
			if(R)
				if(OweToBusiness(M)<ASKTOPAY)
					var/f=R.GetFloor()
					var/f2=GetFloor()
					var/phrase="on this floor"
					if(f>f2) phrase="up [f-f2] floor\s"
					if(f<f2) phrase="down [f2-f] floor\s"
					Say("[pick("Very well","Sure thing","Right away")], [referPerson(M)], here is a key to [R], it's [phrase].  Enjoy your stay at [building]!")
					addRep(M,-R:worth,1)
					R:renting=M
					new /obj/G/key(M,"[R] key","[R:tag]")
					response["[M.tag]"]="thanks"
					return 2
				else
					Say("I'm afraid you're a little in my debt as it is--I can't let you rent a room until you've paid up.")
					return
			else if (V)
				Say("All of those rooms are being rented out.")
				return
			else
				if(findtext(msg," room"))
					Say(pick("What sort of room are you looking for?","I'm not sure what sort of room you want.",\
						"What sort of room do you mean?","Could you be more specific, [referPerson(M)]?"))
					response["[M.tag]"]="typeofroom"
					return 2
		..()
