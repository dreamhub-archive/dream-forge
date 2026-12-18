#define MESSAGE_LIMIT 1000
mob
	verb/ChangeComType()
		switch(winget(src, "D_output.butComType", "Text"))
			if("Emote")
				client.command_text="emote "
				winset(src, "D_output.butComType", "Text='OOC'")
			if("OOC")
				client.command_text="OOC "
				winset(src, "D_output.butComType", "Text='Whisper'")
			if("Whisper")
				client.command_text="whisper "
				winset(src, "D_output.butComType", "Text='Say'")
			if("Say")
				client.command_text="say "
				winset(src, "D_output.butComType", "Text='Emote'")
	verb/OOC(msg as text)
		if(length(msg)>MESSAGE_LIMIT)
			src<<"Your message was too long to be displayed: [msg]."
			return
		msg=html_encode(msg)
		world << "<SPAN CLASS=\"OOC\"><b>[src]</b> OOCs: [msg]"
	verb/emote(msg as text)
		if(!msg) return
		if(length(msg)>MESSAGE_LIMIT)
			src<<"Your message was too long to be displayed: [msg]."
			return
		if(copytext(msg,1,2)==";")
			OOC(copytext(msg,2))
			return
		if(copytext(msg,1,2)==":")
			OOC(copytext(msg,2))
			return
		if(usr.GetStatusEffect("Knocked Out")) return 0
		Say("*[msg]")

	verb/say(msg as text)
		if(!msg) return
		if(length(msg)>MESSAGE_LIMIT)
			src<<"Your message was too long to be displayed: [msg]."
			return
		/*if(copytext(msg,1,2)=="*")
			emote(copytext(msg,2))
			return*/
		if(copytext(msg,1,2)==";")
			OOC(copytext(msg,2))
			return
		else if(copytext(msg,1,2)==":")
			OOC(copytext(msg,2))
			return
		if(usr.GetStatusEffect("Knocked Out")) return 0
		Say(msg)
	verb/whisper(msg as text)
		if(!msg) return
		if(length(msg)>MESSAGE_LIMIT)
			src<<"Your message was too long to be displayed: [msg]."
			return
		if(copytext(msg,1,2)=="*")
			Say(msg)
			return
		else if(copytext(msg,1,2)==";")
			OOC(copytext(msg,2))
			return
		else if(copytext(msg,1,2)==":")
			OOC(copytext(msg,2))
			return
		if(usr.GetStatusEffect("Knocked Out")) return 0
		Say(",[msg]")

	proc/Say(msg,mob/M)
		//msg=html_encode(msg)
		if(copytext(msg,1,2)=="*")
			ProcessComm(html_encode(copytext(msg,2,0)),M)
		else if(copytext(msg,1,2)==",")
			ProcessComm(html_encode("whispers, \"[msg]\""),M)
		else
			ProcessComm(html_encode("says, \"[msg]\""),M)
		/*var/list/l=speakview(speech["volume"],src,speech["speaking"])
		var/list/L=realview(speech["volume"],src)
		var/n="[src]"
		if(client)
			n="<b>[src]</b>"
		l<<"[n] says, <SPAN CLASS=[speech["speaking"]]>\"[msg]\"</SPAN>" //#00AAFF
		L-l<<"<SPAN CLASS=[speech["speaking"]]>[src] says something in a language you do not comprehend.</SPAN>"*/

	proc/Emote(msg,mob/M,awarenessreq=0)
		msg=html_encode(msg)
		ProcessComm("[msg]",M,awarenessreq)

	proc/ProcessComm(msg,mob/M,awarenessreq=0)

		// Create messages from this mob, M, and other perspectives
		// Create message deviation for unknown languages
		// Create message deviation for whispers

		// Process primary message with whispers in-tact, build secondary from remaining components
		// Process perspectives on both messages separately, after the fact


		var/n="[src]"
		var/msg1
		var/msg2
		var/msg3
		var/msg4
		var/msgwhisp
		var/msglang
		if(client)
			n="<b>[src]</b>"
		//var/inquote=0
		var/pos=0
		var/pos2=1
		var/list/msgs[]=list()
		var/list/types[]=list()
		var/its=1
		var/tt="0"
		var/whispers=0 //bitflag: 0=no data, 1=just whispers, 2=other, 3=both
		while(its<10&&(pos+1)<length(msg)&&(findtext(msg,"[html_encode("\"")]",(pos+1))||findtext(msg,"[html_encode("*")]",(pos+1))))
			var/newpos=findtext(msg,"[html_encode("\"")]",pos+1)
			var/newpos2=findtext(msg,"[html_encode("*")]",pos+1)
			if(types.len>2)
				whispers|=2
			types+=tt
			if(!newpos||(newpos2&&newpos2<newpos))
				newpos=newpos2
				tt="1"
			else
				tt="0"
			msgs+=copytext(msg,pos2,newpos)
			pos=newpos
			pos2=pos
			its++
		if(pos2<length(msg))
			msgs+=copytext(msg,pos2,0)
			types+=tt
		msg=html_decode(msg)
		if(msgs.len)
			msg=""
			var/DC=(drunkCheck())
			if(DC)
				DC*=10
				if(DC<15) DC=15
				if(DC>100) DC=100
			for(var/v=1 to msgs.len)
				var/t=msgs[v]
				if(t=="*")
					continue
				if(v%2)
					spawn() ProcessEmote(" [t] ",M,awarenessreq)
					if(v>1&&types[v]=="0")
						t=copytext(t,6,0)
					if(v>1&&types[v]=="1")
						t=" [copytext(t,2,0)]"
					msg+="</SPAN>[t]"
					msglang+="</SPAN>[t]"
					msgwhisp+="</SPAN>[t]"
				else
					var/whispered=0
					var/vol=speech["volume"]
					if(lentext(t)<=5)
						continue
					if(types[v]=="1")
						if(copytext(t,3,4)==",")
							t="[copytext(t,1,3)][copytext(t,4,0)]"
							whispered=1
							vol=1
						t=" \"[copytext(t,3,0)]"
						spawn() ProcessSpeech(" [copytext(t,3,0)] ",M,vol)
					else if(types.len>=v+1&&types[v+1]=="1")
						t=copytext(t,1,length(t))
						if(copytext(t,2,3)==",")
							whispered=1
							t="[copytext(t,1,2)][copytext(t,3,0)]"
							vol=1
						spawn() ProcessSpeech(" [copytext(t,2,length(t))] ",M,vol)
					else
						if(copytext(t,6,7)==",")
							t="[copytext(t,1,6)][copytext(t,7,0)]"
							whispered=1
							vol=1
						spawn() ProcessSpeech(" [copytext(t,6,0)] ",M,vol)

					if(DC) t=SlurText(rand(DC-10,DC+10),t)
					if(whispered)
						whispers|=1
						//t="[copytext(t,1,6)][copytext(t,7,0)]"
						msg+="<SPAN CLASS=[speech["speaking"]]whisper>[t]\""
						msgwhisp+="<SPAN CLASS=[speech["speaking"]]whisper>\"{Inaudible}\""
						msglang+="<SPAN CLASS=[speech["speaking"]]>\"{Unintelligible}\""
					else
						msg+="<SPAN CLASS=[speech["speaking"]]>[t]\""
						msglang+="<SPAN CLASS=[speech["speaking"]]>\"{Unintelligible}\""
						msgwhisp+="<SPAN CLASS=[speech["speaking"]]>[t]\""



				/*msg+="[v%2?"</SPAN>":"<SPAN CLASS=[speech["speaking"]]>"][t][v%2?"":"\""]"
				msgwhisp+="[v%2?"</SPAN>":"<SPAN CLASS=[speech["speaking"]]>"][v%2?"[t]":"\"<Unknown language>\""]"
				msglang+="[v%2?"</SPAN>":"<SPAN CLASS=[speech["speaking"]]>"][v%2?"[t]":"\"<Unknown language>\""]"*/

		// Process perspectives
		if(M)
			msg1=msg
			msg2=msg
			pos=1
			while(findtext(msg1,"%name",pos))
				pos2=findtext(msg1,"%name",pos)
				msg1=copytext(msg1,pos,pos2)+"[M.name]"+copytext(msg1,pos2+5,0)
				pos=pos2
			pos=1
			while(findtext(msg2,"%name",pos))
				pos2=findtext(msg2,"%name",pos)
				msg2=copytext(msg2,pos,pos2)+"you"+copytext(msg2,pos2+5,0)
				pos=pos2
			pos=1
			while(findtext(msg1,"%pos",pos))
				pos2=findtext(msg1,"%pos",pos)
				msg1=copytext(msg1,pos,pos2)+"[M.name]'s"+copytext(msg1,pos2+4,0)
			pos=1
			while(findtext(msg2,"%pos",pos))
				pos2=findtext(msg2,"%pos",pos)
				msg2=copytext(msg2,pos,pos2)+"your"+copytext(msg2,pos2+4,0)
			pos=1
			while(findtext(msg1,"%him",pos))
				pos2=findtext(msg1,"%him",pos)
				var/t="[M]\him"
				msg1=copytext(msg1,pos,pos2)+copytext(t,length(t)-2,0)+copytext(msg1,pos2+4,0)
			pos=1
			while(findtext(msg2,"%him",pos))
				pos2=findtext(msg2,"%him",pos)
				msg2=copytext(msg2,pos,pos2)+"you"+copytext(msg2,pos2+4,0)
			var/rnge=3
			if(client)
				rnge=speech["volume"]
			var/list/l=realview(rnge,src)
			var/list/L=speakview(rnge,src,speech["speaking"])
			L-M<<"[n] [msg1]"
			l-(L+M)<<"[n] [msg3]"
			if(M in L)
				M<<"[n] [msg2]"
			else
				M<<"[n] [msg4]"
		else
			var/list/l=realview(speech["volume"],src)
			var/list/whisperl=realview(1,src)
			var/list/L=speakview(speech["volume"],src,speech["speaking"])
			if((whispers&1)==1)
				(whisperl&L)<<"[n] [msg]"
				whisperl-L<<"[n] [msglang]"
				if((whispers&2)==2)
					L-whisperl<<"[n] [msgwhisp]"
					l-L-whisperl<<"[n] [msglang]"
			else
				L<<"[n] [msg]"
				l-L<<"[n] [msglang]"

	proc/ProcessSpeech(msg,mob/M,speechdist)
		if(!client||client.titlescreen) return // Do not process speech of NPCs or players at the login screen, yet.
		msg=lowertext(msg)
		var/msg2=filterpunctuation(" [msg] ")
		sleep(10)
		var/NPC/N=null
		var/list/P=referppl(msg2,speechdist,src)
		var/list/p=referppl(copytext(msg2,1,findtext(msg,",")),speechdist,src)
		if(focus&&istype(focus:loc,/mob)&&get_dist(src,focus:loc)<=speechdist) N=focus:loc
		if(P.len)
			// If we're already focused on a mob, only change on greeting
			var/list/l=text2list(copytext(msg,1,findtext(msg,",")))
			if(wordfinder(msg2,"Greeting"))
				N=P[1]
			else if(wordfinder(msg2,"Talking To"))
				if(istype(N,/NPC))
					if(speech["reference"]==N)
						N.phrase("Talking To Me",src,1,1)
					else
						N.phrase("Sorry",src,1,1)
				N=P[1]
			else if(findtext(msg2,",")&&l.len<=3&&p.len==1) //Increase to <=4, perhaps?
				msg=copytext(msg,findtext(msg,","),0)
				msg+=" greetings" // Corrects greeting issue
				N=p[1]
			else if(!N)
				msg+=" greetings" // Corrects greeting issue
				N=P[1]
			else if(wordfinder(msg2,"Talking To")&&wordfinder(msg2,"Not"))
				if(istype(N,/NPC))
					if(speech["reference"]==N)
						N.phrase("Talking To Me",src,1,1)
					else
						N.phrase("Sorry",src,1,1)
				N=P[1]
			else
				var/list/names=list()
				var/mob/m=P[1]
				names=text2list2(lowertext("[m]"))
				if(wordmatrix["[ckey(m.job)]"])
					for(var/v in wordmatrix["[ckey(m.job)]"])
						names+=fixText(v)
				var/list/L=text2list2(fixText(msg2))
				L-=names
				if(!L.len)
					msg+=" greetings" // Correct greeting issue
					N=P[1]

		else if(!N) //wordfinder(msg2,"Greeting")||!N)
			var/beat=10
			for(var/mob/m in realview(speechdist,src))
				if(m!=src&&get_dist(src,m)-((get_dir(src,m)&src.dir)**0)*2<=beat)
					beat=get_dist(src,m)-((get_dir(src,m)&src.dir)**0)*2
					N=m
		if(N) // Add checks for other kinds of busy here...
			if(!N:client&&!N:tmpmisc["sitting"]) N:dir=get_dir(N,src)
			if(!focus||focus:loc!=N)
				speech["reference"]=N
				SwapFocus(N)
			else
				speech["reference"]=null
			if(istype(N,/NPC)&&N.GetFloor()==GetFloor())
				N:Dialogue(src,msg2,speech["speaking"])

	proc/ProcessEmote(msg,mob/M,awarenessreq)
		if(!client||client.titlescreen) return // Do not process speech of NPCs or players at the login screen, yet.



var/list/slurIndex = list(\
	"s"=list("" = "sh", "h" = "sch", "y" = "shi", "i" = "shi", "s" = "ssh", "t" = "sht"),\
	"l"=list("" = "r", "l" = "rr", "e" = "l"),\
	"n"=list("" = "n", "g" = "n", "k" = "n"),\
	"o"=list("" = "o", "re" = "oar", "n" = "un"),\
	"t"=list("c" = "sc", "i" = "sh", "" = "h", "o" = "ta", "h" = "th"),\
	"a"=list("" = "a", "w" = "w"),\
	"c"=list("" = "c", "i" = "sh","y"="sh","e"="sh"),\
	"h"=list("" = "h", "e" = "ha"),\
	"x"=list("" = "ksh"),\
	""=list("" = "", "t" = "t"))

proc/SlurText(degree=0, text)
	if(!degree) return text
	var/ret="",pos=1,len=length(text),orig
	var/list/index,index2
	while(pos<=len)
		if(prob(degree))
			orig=copytext(text,pos,pos+1)
			index=slurIndex[lowertext(orig)]
			if(index)
				if(pos<len)
					index2=index[copytext(text,pos+1,pos+2)]
					if(index2)
						if(length(index2)>1)
							if(text2ascii(text,pos)<=0x5A)
								if(pos==len||text2ascii(text,pos+1)<=0x5A) ret+=uppertext(index2)
								else ret += uppertext(copytext(index2,1,2))+copytext(index2,2)
							else ret += index2
						else
							if(text2ascii(text,pos)<=0x5A) ret+=uppertext(index2)
							else ret+=index2
						pos+=2
						continue
				if(length(index[""])>1)
					if(text2ascii(text,pos)<=0x5A)
						if(pos==len||text2ascii(text,pos+1)<=0x5A) ret+=uppertext(index[""])
						else ret+=uppertext(copytext(index[""],1,2))+copytext(index[""],2)
					else ret+=index[""]
				else
					if(text2ascii(text,pos)<=0x5A) ret+=uppertext(index[""])
					else ret+=index[""]
				pos++
				continue
		ret+=copytext(text,pos,pos+1)
		pos++
	return ret

