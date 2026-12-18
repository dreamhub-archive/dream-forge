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

proc/ShareFaction(mob/M1, mob/M2)
	for(var/vv in M1.factions)
		if(vv in M2.factions)
			return 1
	return 0

proc/GetFactionRelation(faction1, faction2)
	var/def/faction/FF=locate("faction_[faction1]")
	if(FF)
		if(FF.relations[faction2])
			return FF.relations[faction2]
		else
			return FF.defaultrelation
	else
		return 0


proc/GetFactionRelationByMob(mob/MM, faction)
	var/def/faction/FF=locate("faction_[faction]")
	if(FF&&MM.factions.len)
		var/low=5
		for(var/vv in MM.factions)
			if(FF.relations[vv])
				if(FF.relations[vv]<low)
					low=FF.relations[vv]
			else if(FF.defaultrelation<low)
				low=FF.defaultrelation
		return low
	else
		return 0


proc/GetFactionRelationByMobs(mob/M1,mob/M2,secondcall=0)
	if(M1.factions.len)
		if(M2.factions.len)
			var/low=5
			for(var/ww in M1.factions)
				var/def/faction/FF=locate("faction_[ww]")
				if(FF)
					for(var/vv in M2.factions)
						if(FF.relations[vv])
							if(FF.relations[vv]<low)
								low=FF.relations[vv]
						else if(FF.defaultrelation<low)
							low=FF.defaultrelation
			return low
		else
			var/low=5
			for(var/ww in M1.factions)
				var/def/faction/FF=locate("faction_[ww]")
				if(FF&&FF.defaultrelation<low)
					low=FF.defaultrelation
			return low

	else if(!secondcall)
		return GetFactionRelationByMobs(M2,M1,1)
	else
		return 0

def/faction
	var/tmp/defaultrelation = NEUTRAL
	var/list/relations[] = list()
	var/tmp/kind = ORGANIZATION
	var/list/ranks[] = list("Associate")
	var/list/ranks2[] = list()
	var/tmp/requirements[] = list()
	var/tmp/factionspiel = "Join us.  We're awesome."
	var/tmp/officialname
	New()
		..()
		tag="faction_[name]"
		if(!officialname) officialname = name
		relations["[name]"]=SAMESIDE
		spawn(10)
			// Re-build links to prevent problems; always take lower reputation
			for(var/vv in relations)
				var/def/faction/FF=locate("faction_[vv]")
				if(FF.relations["[name]"]&&FF.relations["[name]"]<relations[vv])
					relations[vv]=FF.relations["[name]"]
				else if(relations[vv])
					FF.relations["[name]"] = relations[vv]
				else
					relations[vv] = defaultrelation
					FF.relations["[name]"] = defaultrelation


	proc/ReqsMet(mob/MM)
		var/tmp/pass = 1
		for(var/vv in requirements)
			if((vv in MM.attribute))
				if(MM.attribute[vv] < requirements[vv])
					pass = 0
					break
			else if(MM.getSkillLevel(vv) < requirements[vv])
				pass = 0
				break
		return pass

	proc/Admit(mob/MM, rank = 1)
		if(!(name in (MM.factions)))
			MM.factions[name] = ranks[rank]

// Orecrest-specific
// Noble houses
	Orecrest
		House
			kind=POLITICAL
			ranks = list("Associate", "Retainer", "Knight", "Champion")
			ranks2 = list("Associate", "Scrivener", "Baron", "Count", "Duke")
			Linius
				officialname = "House Linius"
				factionspiel = "House Linius currently rules Orecrest.  We are the popular House, beloved for \
								our compassion and respected for our nobility, both at home and \
								abroad.  Those who appreciate the value of Orecrest's reputation for good works \
								are welcome among our ranks."
				requirements = list("personality" = 50)
				relations=list("Raeis"=NEUTRAL,"Maskellian"=RIVAL,"Oceron"=FRIENDLY,"Quiliveth"=RIVAL)
			Raeis
				officialname = "House Raeis"
				factionspiel = "House Raeis is truly the most powerful House in Orecrest.  We command the \
								majority of Orecrest's most valuable resources and ours are the most impressive \
								holdings in the nation.  We are always seeking promising entrepreneurs and savvy \
								politicians with a pro-business attitude to assist in our daily operations."
				requirements = list("intelligence" = 45)
				relations=list("Linius"=NEUTRAL,"Maskellian"=FRIENDLY,"Oceron"=RIVAL,"Quiliveth"=RIVAL)
			Maskellian
				officialname = "House Maskellian"
				factionspiel = "House Maskellian is a people's House.  We leverage our Mask legacy to achieve \
								what is best for the actual people of Orecrest.  We are recruiting \
								discreet and skilled individuals who aren't afraid to make tough decisions and \
								get involved with the community."
				requirements = list("dexterity" = 45)
				relations=list("Linius"=RIVAL,"Raeis"=FRIENDLY,"Oceron"=RIVAL,"Quiliveth"=NEUTRAL)
			Oceron
				officialname = "House Oceron"
				factionspiel = "House Oceron is the proudest of the Orecrestian Houses.  We honor our craftsmen \
								heritage through military service and personal discipline, \
								aiming to promote these principles in future generations.  We welcome any who \
								strive to better themselves and the great nation of Orecrest."
				requirements = list("strength" = 45)
				relations=list("Linius"=FRIENDLY,"Maskellian"=RIVAL,"Raeis"=RIVAL,"Quiliveth"=NEUTRAL)
			Quiliveth
				officialname = "House Quiliveth"
				factionspiel = "House Quiliveth is the House for change in Orecrest.  The other Houses just \
								play their games while the country stagnates and its people suffer. \
								We need individuals of action to take up our creed and fight the oppression of \
								modern Orecrest."
				requirements = list("intelligence" = 45)
				relations=list("Linius"=RIVAL,"Maskellian"=NEUTRAL,"Raeis"=RIVAL,"Oceron"=NEUTRAL)
		Guild
			Mining_Guild
			Crimson_Hammer
				relations=list("Quiliveth"=FRIENDLY,"Mining Guild"=RIVAL)
		Cartel
			kind=CARTEL
			ranks = list("Associate", "Agent")
			Indigo_Brand
				defaultrelation=RIVAL
				relations=list("Orecrest Militia"=HOSTILE)
		Military
			kind=MILITARY
			Orecrest_Militia
				relations=list("Raeis"=NEUTRAL,"Maskellian"=RIVAL,"Oceron"=FRIENDLY,"Quiliveth"=RIVAL,"Indigo Brand"=HOSTILE)


// Non-joinable
	Tame
		defaultrelation=NEUTRAL
	Beast
		defaultrelation=HOSTILE
	Wildlife
		defaultrelation=HOSTILE
	Hunter
		defaultrelation=ENEMY

