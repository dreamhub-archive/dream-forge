#define SAMESIDE	3
#define ALLIES		2
#define FRIENDLY	1
#define NEUTRAL		0
#define RIVAL		-1
#define HOSTILE		-2
#define ENEMY		-3

#define CARTEL			1
#define ORGANIZATION	2
#define GUILD			3
#define MILITARY		4
#define	POLITICAL		5
#define	RELIGION		6

NPC/recruiter
	//phrase(T,mob/M,caps,sayit,argument)
	dialogue(mob/MM,msg,lang)
		var/phrase
		if(IsEnemy(MM)) return
		if(wordfinder(msg,"Join") && wordfinder(msg,"Faction"))
			var/def/faction/FF=locate("faction_[factiontag]")
			if(ShareFaction(src,MM))
				phrase = "Already Member"
			if(MM.factions.len > 0)
				phrase = "Refusal Another Faction"
			else if(GetFactionRelationByMobs(src,MM) < NEUTRAL)
				phrase = "Refusal Bad Terms"
			// else if ReqsCheck
			else if(FF.ReqsMet(MM))
				// You're in! -- should probably be a prompt to see if you're certain
				phrase = "Acceptance"
				FF.Admit(MM)
			else
				phrase = "Refusal Qualifications"
		else if(wordfinder(msg,"Faction"))
			if(ShareFaction(src,MM))
				phrase = "Member Banter"
			else
				phrase = "Faction Description"
		SpecialPhrase(phrase, MM, 1, 1, )
		..()


	proc/SpecialPhrase(phrase, mob/MM)
		var/rtn
		var/refer=referPerson(MM)
		var/def/faction/FF=locate("faction_[factiontag]")
		switch(phrase)
			if("Already Member")
				rtn = "You are already a member here, [refer]."
			if("Refusal Another Faction")
				rtn = "Sorry, but we are seeking members with fewer outstanding obligations, [refer]."
			if("Refusal Bad Terms")
				rtn = "You are not welcome here, [refer]."
			if("Refusal Qualifications")
				rtn = pick( \
							"You do not meet our qualifications, [refer].", \
							"Come back once you meet our qualifications, [refer].")
			if("Acceptance")
				rtn = pick( \
							"I am pleased to welcome you into [FF.officialname], [refer].", \
							"You are now a proud member of [FF.officialname], [refer].", \
							"Congratulations, [refer], and welcome to [FF.officialname].",\
							"Then allow me to welcome you to [FF.officialname], [refer].")
			if("Solicitation")
				rtn = pick( \
							"You should consider joining [FF.name], [refer].")
			if("Faction Description")
				rtn = FF.factionspiel
			if("Member Banter")
				rtn = "[FF.officialname]'s glad to have you, [refer]."
		if(rtn) Say(rtn)


