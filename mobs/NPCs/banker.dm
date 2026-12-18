NPC/banker
	job="banker"
	dialogue(mob/M,msg,lang)
		if(wordfinder("Bank"))
			Say("Not finished yet.")




			/*for(var/V in wordmatrix["Owe"])
				var/P=referppl(msg,M.speech["volume"],M)
				var/mob/m=M
				if(P:len)
					m=P[1]
				if(findtext(msg,V)&&building:rep["[m.tag]"]<m.attribute["personality"])
					if(m==M)
						Say("You owe [round((m.attribute["personality"]-(building:rep["[m.tag]"])),5)] Torins.")
					else
						Say("[m] owes [round((m.attribute["personality"]-(building:rep["[m.tag]"])),5)] Torins.")
				else if(findtext(msg,V))
					Say("You don't owe anything at the moment.")*/

obj/G/var/tmp/dyeable=0
obj/G/mannequin
	icon='human.dmi'
	icon_state="mannequin"
	pri_clr="gray"
	name="Human mannequin"
	dyeable = 1
	ReSwapColors()
		..()
		name = "[pri_clr] [initial(name)]"
	Maraq
		icon='maraq.dmi'
		name="Maraq mannequin"
	Aka
		icon='aka.dmi'
		name="Aka mannequin"

