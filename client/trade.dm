mob/var/tmp/obj/trade/trade
mob/verb/AcceptTrade()
	if(trade)
		var/setting=winget(src,"D_trade.butAccept","is-checked")
		if(setting=="true")
			trade.Accept(usr,0)
		else
			trade.Unaccept(usr)
mob/verb/CancelTrade()
	if(trade)
		trade.Cancel(usr)




obj/trade
	var/obj/list/offer1[]=list()
	var/obj/list/offer2[]=list()
	var/accept1=0
	var/accept2=0
	var/mob/m1
	var/mob/m2
	var/list/amnts[]=list()
	var/image/tradeprompt
	var/obj/startobj
	var/startamnt=0
	New(mob/M1,mob/M2,obj/O,amnt)
		//amount=amnt
		m1=M1
		m2=M2
		//o=O
		if(m1&&m2)
			m1.trade=src
			m2.trade=src
			loc=m1.loc
			if(O)
				startobj=O
				startamnt=amnt
			if(!istype(m1,/NPC)&&m2.client)
				tradeprompt=new('trade.dmi',src,"start",100,)
				tradeprompt.pixel_y=32
				m2<<tradeprompt
			else
				Start()
		else
			del src
		..()
	Click()
		if(m2==usr)
			Start()


	proc/Additem(mob/MM,obj/O,amnt,eval=1)
		if(amnt<0)
			offer1.Remove(O)
			offer2.Remove(O)
			amnts["\ref[O];[MM]"]=0
		else
			if(MM==m1)
				offer1.Add(O)
			else if(MM==m2)
				offer2.Add(O)
			amnts["\ref[O];[MM]"]=amnt
		Reset()

		if(eval&&istype(m1,/NPC))
			m1:EvaluateTrade(1)
		if(eval&&istype(m2,/NPC))
			m2:EvaluateTrade(1)


		UpdateTrade()

	proc/UpdateTrade()
		var/items=0
		if(m1.client)
			winset(m1, "D_trade", "is-visible=true")
		if(m2.client)
			winset(m2, "D_trade", "is-visible=true")
		for(var/obj/OO in offer1)
			// Need to check if item is stolen in future
			var/amnt=(++items%2)*2
			if(m1.client)
				winset(m1, "youroffer", "style='body{background-color:#[amnt][amnt][amnt];}'")
				m1<<output(OO, "youroffer:1,[items]")
				m1<<output("[amnts["\ref[OO];[m1]"]]", "youroffer:2,[items]")
			if(m2.client)
				winset(m2, "theiroffer", "style='body{background-color:#[amnt][amnt][amnt];}'")
				m2<<output(OO, "theiroffer:1,[items]")
				m2<<output("[amnts["\ref[OO];[m1]"]]", "theiroffer:2,[items]")
		if(m1.client)
			winset(m1, "youroffer", "cells=2x[items]")  // cut off any remaining cells
		if(m2.client)
			winset(m2, "theiroffer", "cells=2x[items]")  // cut off any remaining cells
		items=0
		for(var/obj/OO in offer2)
			// Need to check if item is stolen in future
			var/amnt=(++items%2)*2
			if(m1.client)
				winset(m1, "theiroffer", "style='body{background-color:#[amnt][amnt][amnt];}'")
				m1<<output(OO, "theiroffer:1,[items]")
				m1<<output("[amnts["\ref[OO];[m2]"]]", "theiroffer:2,[items]")
			if(m2.client)
				winset(m2, "youroffer", "style='body{background-color:#[amnt][amnt][amnt];}'")
				m2<<output(OO, "youroffer:1,[items]")
				m2<<output("[amnts["\ref[OO];[m2]"]]", "youroffer:2,[items]")
		if(m1.client)
			winset(m1, "theiroffer", "cells=2x[items]")  // cut off any remaining cells
		if(m2.client)
			winset(m2, "youroffer", "cells=2x[items]")  // cut off any remaining cells
	proc/Start()
		Unaccept(m1)
		Unaccept(m2)
		Additem(m1,startobj,startamnt)
	proc/Unaccept(mob/MM)
		if(MM==m1)
			accept1=0
			if(m2.client)
				winset(m2,"lblThem","text='They have not accepted'")
		if(MM==m2)
			accept2=0
			if(m1.client)
				winset(m1,"lblThem","text='They have not accepted'")

	proc/Accept(mob/MM,defaccept)
		if(MM==m1)
			accept1=1
			if(m2.client)
				winset(m2,"lblThem","text='They have accepted'")
		if(MM==m2)
			accept2=1
			if(m1.client)
				winset(m1,"lblThem","text='They have accepted'")
		// Handle success!
		if(accept1==1&&accept2==1)
			var/HUD/trade/tab/T=locate(/HUD/trade/tab) in offer1
			if(!T)
				T=locate(/HUD/trade/tab) in offer2
			if(T)
				var/Rep //checks whose rep should increase
				var/mob/Repee=T.whose
				if(istype(m1,/NPC))
					Rep=m1
					if(!Repee)
						Repee=m2
				else if(istype(m2,/NPC))
					Rep=m2
					if(!Repee)
						Repee=m1
				var/amnt=Rep:EvaluateTrade(,1)
				if(Rep:building)
					Rep:addRep(Repee,amnt,1)
				else
					Rep:addRep(Repee,amnt)
			for(var/obj/OO in offer1)
				if(istype(OO,/HUD/trade/service)||istype(OO,/HUD/trade/tab))
					del OO
					continue
				if(istype(OO,/E)&&OO:equipped)
					OO:Unequip(m2)
				if(istype(m2,/NPC)&&m2:trader==2)
					if(istype(OO,/obj/G/gold))
						// Technically paying out double; address this later
						m2:building:wealth:amount+=amnts["\ref[OO];[m1]"]
						OO.Move(m2,m1,,amnts["\ref[OO];[m1]"])
					else
						var/list/containers[]=list()
						for(var/obj/furniture/container/c in m2:building:containers)
							for(var/v in c.stocktypes)
								if(istype(OO,v))
									containers+=c
						if(!containers.len)
							OO.Move(m2,m1,,amnts["\ref[OO];[m1]"])
						else
							var/obj/c=pick(containers) // Pick a random container to throw it in
							if(c)
								OO.Move(c,m1,,amnts["\ref[OO];[m1]"])
							else
								del OO
				else
					OO.Move(m2,m1,,amnts["\ref[OO];[m1]"])
			for(var/obj/OO in offer2)
				if(istype(OO,/HUD/trade/service)||istype(OO,/HUD/trade/tab))
					del OO
					continue
				if(istype(OO,/E)&&OO:equipped)
					OO:Unequip(m1)
				if(istype(m1,/NPC)&&m1:trader==2)
					if(istype(OO,/obj/G/gold))
						m1:building:wealth:amount+=amnts["\ref[OO];[m2]"]
						OO.Move(m1,m2,,amnts["\ref[OO];[m2]"])
					else
						var/list/containers[]=list()
						for(var/obj/furniture/container/c in m1:building:containers)
							for(var/v in c.stocktypes)
								if(istype(OO,v))
									containers+=c
						if(!containers.len)
							OO.Move(m1,m2,,amnts["\ref[OO];[m2]"])
						else
							var/obj/c=pick(containers) // Pick a random container to throw it in
							if(c)
								OO.Move(c,m2,,amnts["\ref[OO];[m2]"])
							else
								del OO
				else
					OO.Move(m1,m2,,amnts["\ref[OO];[m2]"])
			End()
			m1<<"<b>Trade successful!"
			m2<<"<b>Trade successful!"
			del src

	proc/Reset()
		accept1=0
		accept2=0
		if(m1.client)
			winset(m1,"lblThem","text='They have not accepted'")
			winset(m1,"butAccept","is-checked=false")
		if(m2.client)
			winset(m2,"lblThem","text='They have not accepted'")
			winset(m2,"butAccept","is-checked=false")
	proc/Cancel()
		End(1)
		m1<<"<b>Trade canceled."
		m2<<"<b>Trade canceled."
		del src
	proc/End(canceled=0)
		if(m1.client)
			winset(m1, "D_trade", "is-visible=false'")
		if(m2.client)
			winset(m2, "D_trade", "is-visible=false'")
		m1.trade=null
		m2.trade=null
		/*if(m1.client)
			for(var/HUD/trade/t in m1.client.screen)
				if(istype(t,/HUD/trade/slot))
					if(istype(t:o,/E)&&t:o:equipped) // was t:o:equipped==2
						t:o:Unequip(m1)
				if(istype(t,/HUD/trade/cart))
					if(!t.contents)
						del t
				else if(t!=src) del t
		if(m2.client)
			for(var/HUD/trade/t in m2.client.screen)
				if(istype(t,/HUD/trade/slot)) // was t:o:equipped==2
					if(istype(t:o,/E)&&t:o:equipped)
						t:o:Unequip(m2)
				if(istype(t,/HUD/trade/cart))
					if(!t.contents)
						del t
				else if(t!=src) del t*/
		//m1.trade=null
		//m2.trade=null

