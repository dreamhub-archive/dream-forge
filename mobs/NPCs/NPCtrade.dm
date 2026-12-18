HUD/trade/cart
	//var/list/deal[]=list()
	//var/list/amnts[]=list()
	var/list/orig_locs[]=list()
	var/store
	New(client/C,B)
		if(!B) return 0
		store=B:tag
		C.screen+=src
		C.mob.cart=src
		owner=C.mob
	proc/AddItem(atom/O,atom/origloc)
		orig_locs["/ref[O]"]=origloc
	proc/RemoveItem(atom/O,n)
		if(!n) n=1 // This doesn't handle amount correctly right now
		O:Move(orig_locs["/ref[O]"],owner,,n)
		orig_locs["/ref[O]"]=null
	Del()
		for(var/obj/G/O in contents)
			spawn() O.Move(orig_locs["/ref[O]"],owner,,O.amount)
		..()
HUD/trade/tab{icon='trade.dmi';icon_state="tab";var/amount;var/mob/whose;var/worth}
HUD/trade/service{icon='trade.dmi';icon_state="service"}
NPC/proc/EvaluateTrade(balance,justeval)
	if(!trade) return 0
	var/worth1=0
	var/worth2=0
	var/cash1=0
	var/cash2=0
	var/tabfound=0
	var/R=src
	// Remove Torins from this NPC's end of the trade first.
	if(building&&trader==2)
		R=building
		if(!building:wealth) building:wealth=new /obj/G/gold(building)
		building:wealth:amount=initial(building:wealth)
		trade:Additem(src,building:wealth,-1,0)

	else
		trade:Additem(src,GP,-1,0)
	for(var/obj/OO in trade.offer1)
		if(istype(OO,/obj/G)&&OO:evidence)
			CrimeManager.Report(OO:evidence,src,(trade:m1!=src)?(trade:m1):(trade:m2))
			phrase("Stolen Goods",(trade:m1!=src)?(trade:m1):(trade:m2),1,1)
			trade.Cancel(src)
			return
		if(istype(OO,/HUD/trade/tab))
			tabfound=1
		if(istype(OO,/obj/G/gold))
			cash1+=trade.amnts["\ref[OO];[trade.m1]"]//["\ref[OO];[trade.m1]"]
		else
			var/mult=0.6
			var/found=0
			if(building) mult=0
			for(var/v in R:treasure)
				if(istype(OO,v))
					mult=1.25
					found=1
					break
			if(!found)
				for(var/v in R:value)
					if(istype(OO,v))
						mult=1
						found=1
						break
			if(!found)
				for(var/v in R:dislike)
					if(istype(OO,v))
						mult=0.4
						found=1
						break
			if(!found)
				for(var/v in R:refuse)
					if(istype(OO,v))
						mult=0
						found=1
						break
			if(trade.amnts["\ref[OO];[trade.m1]"])
				worth1+=round(OO:worth*trade.amnts["\ref[OO];[trade.m1]"]*mult)
			else
				worth1+=round(OO:worth*mult)
	for(var/obj/OO in trade.offer2)
		if(istype(OO,/obj/G)&&OO:evidence)
			CrimeManager.Report(OO:evidence,src,(trade:m1!=src)?(trade:m1):(trade:m2))
			phrase("Stolen Goods",(trade:m1!=src)?(trade:m1):(trade:m2),1,1)
			trade.Cancel(src)
			return
		if(istype(OO,/HUD/trade/tab))
			tabfound=1
		if(istype(OO,/obj/G/gold))
			cash2+=trade.amnts["\ref[OO];[trade.m2]"]//["\ref[OO];[trade.m1]"]
		else
			var/mult=0.6
			var/found=0
			if(building) mult=0
			for(var/v in R:treasure)
				if(istype(OO,v))
					mult=1.25
					found=1
					break
			if(!found)
				for(var/v in R:value)
					if(istype(OO,v))
						mult=1
						found=1
						break
			if(!found)
				for(var/v in R:dislike)
					if(istype(OO,v))
						mult=0.4
						found=1
						break
			if(!found)
				for(var/v in R:refuse)
					if(istype(OO,v))
						mult=0
						found=1
						break
			if(trade.amnts["\ref[OO];[trade.m2]"])
				worth2+=round(OO:worth*trade.amnts["\ref[OO];[trade.m2]"]*mult)
			else
				worth2+=round(OO:worth*mult)
	if(balance)
		if(src==trade:m1)
			if(building&&trader==2)
				// Insert personality trait: grudge holding?
				worth2=round(worth2*(0.5+(0.005*((getRep(trade:m2,1)+getRep(trade:m2,0))/2))))
			else
				worth2=round(worth2*(0.5+(0.005*getRep(trade:m2,0))))
		else
			if(building&&trader==2)
				worth1=round(worth1*(0.5+(0.005*((getRep(trade:m1,1)+getRep(trade:m1,0))/2))))
			else
				worth1=round(worth1*(0.5+(0.005*getRep(trade:m1,0))))
		worth1+=cash1
		worth2+=cash2
		if(worth1!=worth2)
			var/mob/other
			if((src==trade:m2&&worth1>worth2)||(src==trade:m1&&worth2>worth1))
				// This NPC owes the other person.
				// If not a trader, or taking tab payment, just accept.
				if(trader!=2||tabfound)
					trade:Accept(src) // was no 1
					return
				// Place the maximum amount of gold this NPC can manage into the trade.
				// Screw the player at about 2/3 the price (depending a bit on player personality)
				if(src==trade:m2) other=trade:m1
				else other=trade:m2
				if(building)
					// At this rate, you need a personality of 100 to get 100% of the price;
					// Average personality (40) will give you a 70%
					trade:Additem(src,building:wealth,abs(worth1-worth2),0)
				else
					trade:Additem(src,GP,abs(worth1-worth2),0)
				trade:Accept(src,1)
				var/initialamnt=0
				if(building)
					initialamnt=initial(building:wealth)
				else
					initialamnt=initial(GP)
				if(initialamnt<abs(worth1-worth2))
					phrase("Low Funds",other,1,1)
				else
					phrase("Trade Offer",other,1,1)
			else
				// The other person owes this NPC
				if(src==trade:m2) other=trade:m1
				else other=trade:m2
				var/amnt
				if(building)
					amnt=abs(worth1-worth2)
				else
					amnt=abs(worth1-worth2)
				phrase("Trade Suggestion",other,1,1,amnt)
		else
			trade:Accept(src) // Was no 1
		return
	if((src==trade:m2&&worth1>=worth2)||(src==trade:m1&&worth2>=worth1))
		worth1+=cash1
		worth2+=cash2
		if(justeval)
			if(src==trade:m1)
				return worth2
			else
				return worth1
		else
			trade:Accept(src,1)



NPC/proc/tradedialogue(mob/M,msg)
	if(trader==2)
		if(wordfinder(msg,"Get It")||wordfinder(msg,"Pay")||wordfinder(msg,"Trade"))
			if(get_dist(src,M)>1||abs(M:layer-layer)>3)
				Say("Why don't you come over here, [referPerson(M)], and I'll see what I can do.")
				return
			else if(M:container)
				Say("Finish up what you're doing, [referPerson(M)], and then we'll talk.")
			else if(trade&&trade:m1!=M&&trade:m2!=M)
				Say("Hold on, [referPerson(M)], I'm too busy at the moment.")
				return
			else if(trade)
				return
			if(M.cart&&(M.cart:store==key||(building&&M.cart:store==building:tag)))
				if(!trade)
					new /obj/trade(src,M)
				var/n=M.cart.contents.len
				for(var/obj/G/O in M.cart)
					trade:Additem(src,O,O.amount,!(--n))
			else if(!M.cart)
				if(!trade)
					new /obj/trade(src,M)
		if(wordfinder(msg, "Menu"))
			Say("*gestures broadly, \"All of my goods are on display; see for yourself!")



