/*governing attributes:
"strength"
"constitution"
"dexterity"
"intelligence"
"awareness"
"creativity"
"personality"
"luck"
*/

def/attribute
	icon='attributes.dmi'
	New()
		icon_state=name
		var/icon/I1=new(icon,icon_state)
		var/icon/I2=new('skills.dmi',"proficient")
		I1.Blend(I2,ICON_AND)
		icon=I1
		tag="attribute_[name]"
		skillrefs[tag]=src
	Click()
		usr.HelpDisplay("[name] ([usr.getStatTitle(lowertext(name))])",desc)
	Strength
		desc="Strength gauges your physical power and conditioning.  Strong people are well-equipped for most \
			physical activities and are adept at both dealing damage and weathering it.  Warlords, fighters, \
			and sentinels rely heavily upon their strength."
	Constitution
		desc="Constitution offers a composite of your physical and mental resistance.  Constitutional \
			people shrug off pain, poison, and fatigue through sheer force of will and fortitudinous physical \
			development.  Fighters, acrobats, and drinkers require great constitution."
	Dexterity
		desc="Dexterity represents your physical finesse and fine motor skills.  Dexterous people are more limber \
			and better able to conserve energy in movement.  Acrobats, thieves, and assassins lean a great deal upon \
			their dexterity."
	Intelligence
		desc="Intelligence summarizes your mental capacity for knowledge and reasoning.  Intelligent people are \
			better able to absorb information and reach important conclusions.  Scientists, artisans, and politicians \
			find these qualities useful in their crafts."
	Awareness
		desc="Awareness reflects your perception and perspicacity.  Aware people are better able to interpret \
			and understand their surroundings, detecting and tracking entities with ease. Sentinels, wizards \
			and assassins would be lost without their keen awareness."
	Creativity
		desc="Creativity describes your imagination and inventiveness.  Creative people develop amazing \
			creations and pave new paths in their field.  \
			Artists, artisans, and wizards apply their creativity to their passions in previously unseen ways."
	Personality
		desc="Personality conveys your suavity and gregariousness.  Personable people attract friends and \
			generate respect from men and gods alike.  Politicians, warlords, and thieves harness their \
			personality for their own ends."
	Luck
		desc="Luck refers to your proclivity for fortunate events.  Lucky people experience fortuitous twists \
			and turns with alarming regularity.  Everyone could use a little luck."

var/global/list/skillrefs[]=list()
obj/skill
	var/list/governed
	var/realname
	icon='skills.dmi'
	New()
		for(var/t in typesof(type))
			if(!locate(t))
				new t()
		suffix=name
		name=icon_state
		tag="skill_[name];[suffix]"
		skillrefs[tag]=src
		if(realname) name=realname
		var/icon/I1=new(icon,icon_state)
		var/icon/I2=new('skills.dmi',suffix)
		I1.Blend(I2,ICON_AND)
		icon=I1
	Click()
		usr.HelpDisplay("[name] ([suffix])","[desc]  With your attributes, you are [usr.getSkillProf(icon_state)] suited \
		to this skill.")
	Stealth
		icon_state="Stealth"
		governed=list("dexterity"=45,"awareness"=40,"luck"=15)
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	Fishing
		icon_state="Fishing"
		governed=list("awareness"=20,"dexterity"=30,"luck"=30,"strength"=20)
		desc="Fishing is equal parts art and discipline, but actually catching something requires a greater measure of luck."
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	Alchemy
		icon_state="Alchemy"
		governed=list("intelligence"=50,"creativity"=20,"luck"=20,"awareness"=10)
		desc="Alchemy is the application of a natural philosophy whereby the purpose and potential of the universe \
			is carefully studied and measured.  Alchemists represent one of the Realm's distinct scientific \
			frontlines, and while developing alchemical formulae and potions does require a great deal of \
			intelligence, it also demands more creativity and luck than most alchemists care to acknowledge."
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	Herblaw
		icon_state="Herblaw"
		governed=list("intelligence"=50,"creativity"=10,"luck"=10,"awareness"=30)
		desc="Herblaw is the study of flora and its practical application.  The scientific methods and observations \
			required by this field require a great deal of intelligence and awareness with a \
			dash of luck and creativity."
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	Agriculture
		icon_state="Agriculture"
		governed=list("intelligence"=25,"creativity"=25,"luck"=25,"awareness"=25)
		desc="Agriculture is the tradition of cultivating the land to produce crops and raise livestock.  Although often \
			considered a simple lifestyle, in reality, its practice is roughly equal parts skill, business, sense, and luck."
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	BugLore
		realname="Bug Lore"
		icon_state="BugLore"
		governed=list("intelligence"=25,"creativity"=10,"luck"=15,"awareness"=25, "dexterity"=25)
		desc="Bug Lore is the study and application of insects, arachnids, worms, and all manner of creepy crawlies.  \
			Such delicate work requires not only intelligence, but awareness and dexterity, as well.  A little luck and \
			creativity never hurt, either."
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	MithAlc
		realname="Alcohol Mithridatism"
		icon_state="MithAlc"
		governed=list("constitution"=60,"luck"=20,"strength"=20)
		desc="Mithridatism is the practice of consuming a poison in increasingly large doses in order to build up an immunity \
		to it.  Most such resistances are based firmly in constitution with a little luck and strength."
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	ProwPhys
		realname="Physical Prowess"
		icon_state="ProwPhys"
		governed=list("strength"=45,"dexterity"=35,"constitution"=15,"luck"=5)
		desc="Physical prowess represents your raw physical abilities and governs activities such as running and climbing, \
		which are largely based in strength and dexterity."
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	ProwAcro
		realname="Acrobatic Prowess"
		icon_state="ProwAcro"
		governed=list("strength"=30,"dexterity"=40,"constitution"=15,"luck"=15)
		desc="Acrobatic prowess represents your ability to jump, tumble, and balance.  It relies foremost on dexterity and \
		strength, but also requires constitution and luck."
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	ProwAqua
		realname="Aquatic Prowess"
		icon_state="ProwAqua"
		governed=list("strength"=30,"dexterity"=30,"constitution"=30,"luck"=10)
		desc="Aquatic prowess represents your capabilities in the water and uses equal parts strength, dexterity, \
		and constitution to govern swimming, diving, and lung capacity."
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	Authorship
		realname="Authorship"
		icon_state="Authorship"
		governed=list("creativity"=50,"intelligence"=20,"personality"=20,"awareness"=5,"luck"=5)
		desc="Authorship not only describes your writing proficiency, but also your renown as a writer; \
		famed writers are given greater leeway and carry more weight in the literary world.  \
		Creativity is a writer's greatest tool, but intelligence and personality can both significantly \
		influence writing technique."
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	Discretion
		realname="Discretion"
		icon_state="Discretion"
		governed=list("awareness"=30,"personality"=20,"luck"=20,"dexterity"=20,"creativity"=10)
		desc="Discretion allows you to perform illegal or subversive actions \
		in plain sight, by using your personality or taking advantage of your incidental \
		surroundings.  Any time you shoplift, pick a pocket, or cheat at a game of chance, \
		your discretion will determine whether or not anyone takes notice.  Discretion relies \
		most dominantly upon your awareness, but personality, dexterity, luck, and creativity \
		are also important."
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master

mob
	var/list/skills[]=list()
	proc/incSkill(skill,amnt,cap=5000)
		//if(!client) return 0
		if(!locate("skill_[skill];beginner"))
			return 0
		if(!skills["[skill]"])
			skills["[skill]"]=0
		var/t=getSkillTitle(skill)
		var/amnt2=round(amnt*getSkillMod(skill),0.01)
		if(amnt2<=0.01&&amnt>0)
			amnt2=0.01
		if(istype(locate("skill_[skill];beginner"),/obj/skill/technique))
			var/obj/skill/technique/TT=locate("skill_[skill];[t]")
			if(TT&&istype(tmpmisc["combatskills"],/list))
				// Technique division here.
				for(var/vv in tmpmisc["combatskills"])
					incSkill(vv,amnt*tmpmisc["combatskills"][vv],cap)
		// Regular skills here
		if(skills["[skill]"]<cap)
			skills["[skill]"]+=amnt2
			if(skills["[skills]"]>cap)
				skills["[skills]"]=cap
			if(client)
				if(getSkillTitle(skill)!=t)
					//Re-sort this shit here.
					skills=BubbleSort2(skills)
					UpdateSkills()
					if(istype(locate("skill_[skill];beginner"),/obj/skill/combat))
						UpdateCombatMultipliers()
						UpdateCombat()

					if(istype(locate("skill_[skill];beginner"),/obj/skill/technique))
						InitializeAbilities()
						UpdateCombatMultipliers()
						if(technique.name==skill)
							SwapTech(skill)
						UpdateCombat()

mob/proc
	getSkillTitle(m)
		var/t=""
		var/n=0
		if(!(m in skills))
			return t
		if(skills["[m]"])
			n=skills["[m]"]
		if(n>=5000)
			t="grand master"
		else if(n>=2500)
			t="master"
		else if(n>=1800)
			t="exceptional"
		else if(n>=1200)
			t="distinguished"
		else if(n>=750)
			t="professional"
		else if(n>=400)
			t="noteworthy"
		else if(n>=200)
			t="proficient"
		else if(n>=50)
			t="novice"
		else if(n>=15)
			t="beginner"
		return t

	getSkillLevel(m,withmod=0)
		var/t=0
		var/n=0
		if(!(m in skills))
			return 0
		if(skills["[m]"])
			n=skills["[m]"]
		/*if(withmod&&(m in tmpmisc["combatskillsinuse"]))
			world<<"old [n]"
			n*=tmpmisc["combatskills"][m]
			world<<"[m] sweet [n]"*/
		if(n>=5000)
			t=8
		else if(n>=2500)
			t=7
		else if(n>=1800)
			t=6
		else if(n>=1200)
			t=5
		else if(n>=750)
			t=4
		else if(n>=400)
			t=3
		else if(n>=200)
			t=2
		else if(n>=50)
			t=1
		// t is already 0
		//else if(n>=20)
		//	t=0
		return t
	getSkillGradient(m)
		var/t=0
		var/n=0
		if(!(m in skills))
			return 0
		if(skills["[m]"])
			n=skills["[m]"]
		if(n>=5000)
			t=8+(n/10000)
		else if(n>=2500)
			t=7+(n/5000)
		else if(n>=1800)
			t=6+(n/2500)
		else if(n>=1200)
			t=5+(n/1800)
		else if(n>=750)
			t=4+(n/1200)
		else if(n>=400)
			t=3+(n/750)
		else if(n>=200)
			t=2+(n/400)
		else if(n>=50)
			t=1+(n/200)
		// t is already 0
		//else if(n>=20)
		//	t=0
		return t
	getSkillMod(m)
		var/n=0
		var/obj/skill/s=locate("skill_[m];beginner")
		if(s)
			if(istype(s,/obj/skill/technique))
				return (tmpmisc["combatskills"]["technique"]+0.75)
			else
				for(var/v in s.governed)
					n+=s.governed[v]*0.01*(attribute[v]/40)
				n=round(n,0.1)
		return n
	getSkillProf(m)
		var/n=getSkillMod(m)
		var/t
		if(n>=2.5)
			t="perfectly"
		else if(n>=2)
			t="amazingly"
		else if(n>=1.5)
			t="exceptionally"
		else if(n>=1.3)
			t="very well"
		else if(n>=1.1)
			t="well"
		else if(n>=0.9)
			t="averagely"
		else if(n>=0.7)
			t="not well"
		else if(n>=0.5)
			t="poorly"
		else
			t="atrociously"
		return t

	getStatTitle(m)
		var/t="Unknown"
		var/n=0
		if(attribute["[lowertext(m)]"])
			n=attribute["[lowertext(m)]"]
		else return t
		if(tmpmisc["Pro_[m]"])
			n+=tmpmisc["Pro_[m]"]
		if(n>=100)
			t="Perfect"
		else if(n>=90)
			t="Godlike"
		else if(n>=80)
			t="Superhuman"
		else if(n>=70)
			t="Amazing"
		else if(n>=65)
			t="Exceptional"
		else if(n>=60)
			t="Excellent"
		else if(n>=55)
			t="Great"
		else if(n>=50)
			t="Good"
		else if(n>=45)
			t="Above Average"
		else if(n>=40)
			t="Average"
		else if(n>=35)
			t="Below Average"
		else if(n>=30)
			t="Low"
		else if(n>=25)
			t="Poor"
		else if(n>=20)
			t="Pitiful"
		else if(n>=15)
			t="Pathetic"
		else
			t="Abysmal"
		return t

	getSkillExperience(n)
		var/t=""
		switch(n)
			if("grand master")
				t=5000
			if("master")
				t=2500
			if("exceptional")
				t=1800
			if("distinguished")
				t=1200
			if("professional")
				t=750
			if("noteworthy")
				t=400
			if("proficient")
				t=200
			if("novice")
				t=50
			if("beginner")
				t=15
		return t
