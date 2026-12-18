NPC
	proc/Dialogue(atom/M,msg,lang)
		if(GetStatusEffect("Knocked Out")) return
		msg=" [lowertext(msg)] "
		// Put faction modifiers/drunkenness first impression type stuff here
		var/delresponse=0
		if(response["[M.tag]"])
			delresponse=1
		if(!(lang in misc["languages"]))
			Say(pick("I can't understand a word you're saying--\
			speak [speech["speaking"]], please.","What?","I can't understand you.",\
			"Can you speak [speech["speaking"]]?"))
			return 0
		else
			// Insulted
			if(wordfinder(msg,"Insults"))
				phrase("Insulted",M,1,1)
				response["[M.tag]"]="sorry"
				return 0
			// Asked to join
			if(wordfinder(msg,"Take a Seat")&&ismob(M)&&M:tmpmisc["sitting"])
				if(tmpmisc["onduty"])
					phrase("On Duty",M,1,1)
				else if(getRep(M)>30)
					phrase("Thanks",M,1,1)
					for(var/obj/furniture/chair/C in M.loc)
						if(!C.seating)
							queue.Add(list("Move [M]_join[rand(1,1000)]"=C))
							queue.Add(list("Sit [C][rand(1,1000)]"=C))
							break
				else
					phrase("No Thanks",M,1,1)
				return 0



			// Asked to leave
			/*if(wordfinder(msg,"FemFlatery"))
				if(getRep(M)>75)
					Say("I thought we were friends, [referPerson(M)].")
					addRep(M,-1)
				else if(getRep(M)>50)
					Say("Why would you say that about me, [referPerson(M)]?")
					addRep(M,-2)
				else if(getRep(M)>25)
					Say("Watch your tongue [referPerson(M)].")
					addRep(M,-5)
				else
					Say(pick("I don't like you, [referPerson(M)], watch your back.","I should kick your ass for that, [referPerson(M)].","Dammit [referPerson(M)]!  I wish combat were in..."))
					addRep(M,-10)
				response["[M.tag]"]="sorry"
				return 0
			if(wordfinder(msg,"MaleFlatery"))
				if(getRep(M)>75)
					Say("I thought we were friends, [referPerson(M)].")
					addRep(M,-1)
				else if(getRep(M)>50)
					Say("Why would you say that about me, [referPerson(M)]?")
					addRep(M,-2)
				else if(getRep(M)>25)
					Say("Watch your tongue [referPerson(M)].")
					addRep(M,-5)
				else
					Say(pick("I don't like you, [referPerson(M)], watch your back.","I should kick your ass for that, [referPerson(M)].","Dammit [referPerson(M)]!  I wish combat were in..."))
					addRep(M,-10)
				response["[M.tag]"]="sorry"
				return 0*/
			if(dialogue(M,msg,lang)==2)
				delresponse=0
			if(delresponse)
				response["[M.tag]"]=null
			return 1
		return 0

	proc/dialogue(atom/M,msg,lang)
		..()
		// check this trader stuff
		if(trader)
			tradedialogue(M,msg)
		if(response["[M:tag]"]=="howareyou")
			if(wordfinder(msg,"Not Well"))
				Say("I am sorry to hear that, [M:name], I hope things get better for you.")
				return
			if(wordfinder(msg,"Well"))
				Say("Good to hear.")
				return
		if(response["[M:tag]"]=="sorry")
			if(wordfinder(msg,"Sorry"))
				phrase("Apologized To",M,1,1)
		if(response["[M:tag]"]=="thanks")
			if(wordfinder(msg,"Thank"))
				phrase("Welcome",M,1,1)
				return
		if(wordfinder(msg,"How Are You"))
			Say("I am well, [M:name], how are you?");response["[M.tag]"]="howareyou";return 2
		else if(wordfinder(msg,"Greeting"))
			if(job=="wench"){spawn(){queue.Add(list("Move [M][rand(1,1000)]"=M))}Say("[phrase("Greeting",M,1,0)], [phrase("Help You",M,0,0)]")}
			else phrase("Greeting",M,1,1)
		if(wordfinder(msg,"Who Are You"))
			if(!desc) Say("I am [src], [job].")
			else Say((uppertext(copytext(desc,1,2)) == copytext(desc,1,2) ? desc : "I am [src], [desc]."))
			return
		if(wordfinder(msg,"Farewell"))
			if(job=="wench"){spawn(){queue.Add(list("Move [rand(1,1000)]"=misc["saveobj"]))}}
			Say(pick("Goodbye, [M:name].","Farewell, [M:name]."))
			del M:focus
			return
		if(wordfinder(msg,"Leave"))
			phrase("Why Should I",M,1,1)
			return
		if(wordfinder(msg,"Stop"))
			queue.Add("Stop")
			return
		if(wordfinder(msg,"Move")&&ismob(M)&&!incombat)
			if(loc==misc["saveobj"]||loc == locate(misc["saveobj"])||getRep(M)<30)
				phrase("No Thanks",M,1,1)
			else
				var/list/dirlist = list(1,2,4,8)
				phrase("As You Wish",M,1,1)
				var/origloc = loc
				while(dirlist.len)
					var/vv = pick(dirlist)
					Move(get_step(src,vv))
					if(loc != origloc)
						break
					else
						dirlist-=vv

			return 0
		if(wordfinder(msg,"Come"))
			if(tmpmisc["onduty"])
				if(getRep(src)<75)
					phrase("On Duty",M,1,1)
					return
				else
					phrase("On Duty But",M,1,1)
			if(getRep(src)>50)
				phrase("What Is It",M,1,1)
				queue.Add(list("Move [M][rand(1,1000)]"=M))
			else
				phrase("Why Should I",M,1,1)
			return

	proc/phrase(T,mob/M,caps,sayit,argument)
		if(GetStatusEffect("Knocked Out"))
			return
		var/phrase
		var/list/responses[]=list()
		var/refer=referPerson(M)
		var/punctuation
		var/repchange=0
		switch(T)
			if("Greeting")
				if(M)
					if(getRep(M)>75)
						if(sayit)
							responses+="[refer]!  How are you?"
						punctuation=pick(".","!")
					if(getRep(M)>50)
						responses+="good day to you, [refer]"
						responses+="hey, [refer]"
						responses+="why, hello there, [refer]"
						if(sayit)
							responses+="oh, [refer], it's you!"
						punctuation=pick(".","!")
					if(getRep(M)>25)
						responses+="greetings, [refer]"
						responses+="greetings"
						responses+="hello, [refer]"
						responses+="hello there, [refer]"
						responses+="hello"
						responses+="hi"
						responses+="hi, [refer]"
						responses+="hi"
						responses+="well met, [refer]"
					else
						responses+="what is it, [refer]"
						responses+="make it snappy, [refer]"
						responses+="be quick about it, [refer]"
						responses+="oh...[refer]...it's you"
						responses+="quickly, [refer], I have more important things to do"
			if("Sorry")
				if(M)
					if(getRep(M)>75)
						responses+="my sincerest apologies, [refer]"
						responses+="I am truly sorry, [refer]"
						responses+="you'll have to forgive me, [refer]"
					if(getRep(M)>50)
						responses+="sorry, [refer]"
						responses+="forgive me, [refer]"
					if(getRep(M)>25)
						responses+="sorry, [refer]"
						responses+="my apologies, [refer]"
						responses+="I apologize, [refer]"
					else
						responses+="whatever, [refer]"
			if("Apologized To")
				if(M)
					if(getRep(M)>75)
						responses+="that's ok, [refer], I could never get mad at you"
						repchange=1
					if(getRep(M)>50)
						responses+="it's alright, [refer], I knew you didn't mean it"
						repchange=2
					if(getRep(M)>25)
						responses+="apology accepted, [refer]"
						responses+="that's more like it, [refer]"
						responses+="you'd better be"
						repchange=2
					else
						responses+="yeah right, [refer], I know you meant it..."
						responses+="sorry doesn't cut it, [refer]"
						responses+="too little, too late"
						repchange=1

				return
			if("Talking To Me")
				if(M)
					if(getRep(M)>75)
						responses+="I'm sorry, but I swear you were talking to me, [refer]"
					if(getRep(M)>50)
						responses+="I'm pretty sure you were talking to me, [refer]"
					if(getRep(M)>25)
						responses+="I'm not stupid, [refer]"
						responses+="I don't think so, [refer]"
						responses+="yeah, whatever, [refer]"
						responses+="whatever, [refer]"

					else
						responses+="I hate you"
						responses+="don't be dumb, [refer]"
			if("Help You")
				if(M)
					if(getRep(M)>25)
						responses+="what can I get for you?"
						responses+="what can I get you?"
						responses+="what can I do for you?"
						responses+="what would you like?"
						responses+="do you need anything?"
						responses+="do you need something?"
						responses+="want anything?"
						responses+="want something?"
						responses+="can I get you anything?"
						responses+="can I get you something?"
						responses+="anything you'd like?"
					else
						responses+="why are you bothering me?"
						responses+="what the hell do you need?"
						responses+="what the hell do you want?"
						responses+="what can I do to get you to leave me alone?"
			if("Here you are")
				if(M)
					if(getRep(M)>75)
						responses+="enjoy, [refer]"
					if(getRep(M)>25)
						responses+="here you are"
						responses+="here you are, [refer]"
						responses+="here you go"
						responses+="here you go, [refer]"
						responses+="here"
						responses+="here, [refer]"
					else
						responses+="take it, [refer]"
			if("Welcome")
				if(M)
					if(getRep(M)>75)
						responses+="anything for you, [refer]"
					if(getRep(M)>50)
						responses+="you are more than welcome, [refer]"
						responses+="happy to help, [refer]"
						responses+="it was nothing, really"
					if(getRep(M)>25)
						responses+="you're welcome, [refer]"
						responses+="no problem, [refer]"
						responses+="any time, [refer]"
					else
						responses+="yeah, whatever, [refer]"
						repchange=1
			if("Thanks")
				if(M)
					if(getRep(M)>50)
						responses+="thank you very much"
						responses+="thank you very much, [refer]"
					if(getRep(M)>30)
						responses+="thank you"
						responses+="thank you, [refer]"
						responses+="thanks"
						responses+="thanks, [refer]"
						responses+="don't mind if I do"
						responses+="don't mind if I do, [refer]"
					else
						responses+="thanks...I guess"
						responses+="if you insist"
						responses+="if you insist, [refer]"
			if("As You Wish")
				if(M)
					if(getRep(M)>50)
						responses+="anything for you"
						responses+="anything for you, [refer]"
						responses+="[pick("with","my")] pleasure"
						responses+="[pick("with","my")] pleasure, [refer]"
						responses+="as you would have it, [refer]"
					if(getRep(M)>25)
						responses+="whatever you like, [refer]"
						responses+="whatever you like"
						responses+="as you wish, [refer]"
						responses+="alright"
						responses+="alright, [refer]"
						responses+="of course, [refer]"
						responses+="of course"
						responses+="ok, [refer]"
						responses+="ok"
					else
						responses+="if I must"
						responses+="if I must, [refer]"
						responses+="only because I have to"
						responses+="only because I have to, [refer]"
						responses+="whatever"
						responses+="whatever, [refer]"
			if("What Is It")
				if(M)
					if(getRep(M)>50)
						responses+="what's up, [refer]?"
						responses+="what's going on, [refer]?"
					else if(getRep(M)>25)
						responses+="what is it, [refer]?"
						responses+="can I help you, [refer]?"
						responses+="what do you need, [refer]?"
						responses+="what can I do for you, [refer]?"
					else
						responses+="why are you bothering me, [refer]?"
						responses+="leave me alone"
						responses+="stop pestering me"
			if("Why Should I")
				if(M)
					if(getRep(M)>50)
						responses+="not right now, [refer]"
						responses+="I can't right now, [refer]"
						responses+="maybe later, [refer]"
					else if(getRep(M)>25)
						responses+="why should I, [refer]?"
						responses+="why would I do that, [refer]?"
						responses+="what makes you think I'd do that?"
						responses+="not likely, [refer]"
						responses+="I don't think so, [refer]"
					else
						responses+="hmph"
						responses+="you couldn't pay me, [refer]"
						responses+="no way, [refer]"
						responses+="not gonna happen, [refer]"

			if("On Duty")
				if(M)
					if(getRep(M)>50) // Add sorry phrases if high rep
						var/pp=phrase("Sorry",M,1,0)
						responses+="[pp], I'm working right now"
						responses+="[pp], I'm too busy right now"
						responses+="[pp], I have work to attend to"
					else if(getRep(M)>25)
						responses+="I'm working right now, [refer]"
						responses+="I'm too busy right now"
						responses+="I have work to attend to"
					else
						responses+="can't you see I'm working?"
						responses+="are you blind?  I'm working right now"
						responses+="not even if I weren't on duty"
						responses+="I'm busy working right now, thank the gods"
			if("On Duty But")
				if(M)
					if(getRep(M)>50) // Add sorry phrases if high rep
						responses+="screw work"
					else if(getRep(M)>25)
						responses+="I'm supposed to be working right now, but whatever"
						responses+="okay, work can wait"
					else
						responses+="I don't know why I'm doing this; I'm supposed to be working"

			if("Trade Offer")
				if(M)
					if(getRep(M)>50) // Add sorry phrases if high rep
						responses+="this is the best I can offer you"
						responses+="for you I have an amazing deal"
					else if(getRep(M)>25)
						responses+="I believe this is a fair price"
						responses+="how about this generous offer"
						responses+="a fair price, to be sure"
					else
						responses+="this is all I'm going to give you"
						responses+="I hope this is enough for your crap"
			if("Trade Suggestion")
				if(M)
					if(getRep(M)>50) // Add sorry phrases if high rep
						responses+="just for you, [refer], [argument] Torins"
					else if(getRep(M)>25)
						responses+="yours for only [argument] Torins"
						responses+="I would like [argument] Torins for this"
						responses+="that'll be [argument] Torins, [refer]"
					else
						responses+="give me [argument] Torins for this"
						responses+="I want [argument] Torins for that"
			if("Low Funds")
				if(M)
					var/pp=phrase("Sorry",M,1,0)
					if(getRep(M)>50) // Add sorry phrases if high rep
						responses+="[pp], but I'm a bit short right now"
					else if(getRep(M)>25)
						responses+="[pp]; I don't have enough to give you"
					else
						responses+="this is all I can give you"
			if("No Funds")
				if(M)
					var/pp=phrase("Sorry",M,1,0)
					if(getRep(M)>50) // Add sorry phrases if high rep
						responses+="[pp], but I'm flat broke"
					else if(getRep(M)>25)
						responses+="[pp], but I can't give you anything for that"
					else
						responses+="I can't give you anything for that, [refer]"

			if("Insulted")
				if(getRep(M)>75)
					responses+="I thought we were friends, [referPerson(M)]"
					repchange=-1
				if(getRep(M)>50)
					responses+="why would you say that about me, [referPerson(M)]?"
					responses+="why are you talking like that, [referPerson(M)]?"
					responses+="please don't talk like that, [referPerson(M)]?"
					responses+="I'd rather you didn't speak that way, [referPerson(M)]"
					if(!repchange) repchange=-2
				else if(getRep(M)>25)
					responses+="watch your [pick("tongue","mouth","tone")], [referPerson(M)]"
					responses+="keep it [pick("civil","clean")], [referPerson(M)]"
					responses+="don't be an ass, [referPerson(M)]"
					responses+="you're disgusting, [referPerson(M)]"
					if(!repchange) repchange=-4
				else
					responses+="I don't like you, [referPerson(M)], watch your back"
					responses+="I should kick your ass for that, [referPerson(M)]"
					responses+="dammit, [referPerson(M)]!"
					responses+="what the hell's your problem, [referPerson(M)]?"
					responses+="shut up, [referPerson(M)]!"
					responses+="I don't have to take your crap, [referPerson(M)]"
					if(!repchange) repchange=-8
			if("Crime Report")
				if(M)
					if(!repchange) repchange=-20
					responses+="Somebody stop that [(M.gender=="male")?"man":"woman"]!"
					responses+="Come back here, [referPerson(M)]!"
					responses+="Guards!"
			if("Stolen Goods")
				if(M)
					if(!repchange) repchange=-20
					responses+="I won't buy your stolen goods!"
					responses+="I can't do business with thieves!"

		if(!responses.len) return
		phrase=pick(responses)
		addRep(M,repchange)
		if(sayit)
			if(copytext(phrase,length(phrase),0) in list(".","!","?"))
				Say("[capitalize(phrase)]")
			else
				Say("[capitalize(phrase)][punctuation?"[punctuation]":"."]")
		if(caps)
			phrase=capitalize(phrase)
		return phrase

	proc/referPerson(mob/M)
		if(M)
			// This should eventually reference qualities like properness or professionalism
			var/refer="[M]"
			var/list/l=text2list2("[M]")
			var/list/L[]=list()
			L+="[M]"
			if(getRep(M)>=75)
				L+=fixText(l[1])
				L+="friend"
				L+="pal"
				L+="buddy"
				L+="comrade"
				L-="[M]"
			// if(getRep(M)<=75&&getRep(M)>=50)
			if(getRep(M)>=50)
				L+=fixText(l[1])
			if(getRep(M)<75)
				L+="[M.gender=="male"?"Mr.":"Ms."] [l[l.len]]"
				L+="[M.gender=="male"?"sir":"m'lady"]"
			if(getRep(M)<30)
				L+="jerk"
				L+="bastard"
			if(getRep(M)<10)
				L+="[M.gender=="male"?"asshole":"bitch"]"
			refer=pick(L)

			return refer

	proc/addRep(mob/M,amnt,B)
		if(B&&building&&!("[M.tag]" in building:rep)){building:rep["[M.tag]"]=0}
		else if(!("[M.tag]" in rep)){rep["[M.tag]"]=M:attribute["personality"]}
		if(B&&building)
			building:rep["[M.tag]"]+=amnt
			if(getRep(M,1)>10000)
				building:rep["[M.tag]"]=10000
			else if(getRep(M,1)<-10000)
				building:rep["[M.tag]"]=-10000
		else
			rep["[M.tag]"]+=amnt
			if(getRep(M)>100)
				rep["[M.tag]"]=100
			else if(getRep(M)<1)
				rep["[M.tag]"]=1

	proc/getRep(mob/M,B)
		if(B&&building&&!("[M.tag]" in building:rep)){building:rep["[M.tag]"]=0}
		else if(!("[M.tag]" in rep)){rep["[M.tag]"]=M:attribute["personality"]}
		if(B&&building){return building:rep["[M.tag]"]}
		return rep["[M.tag]"]

