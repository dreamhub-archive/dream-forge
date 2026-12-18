// Speed=0 indicates that that type isn't selectable itself, but houses substyles.


obj/skill/technique
	var/tmp
		abilities[]=list()
		skills[]=list()
		speed=0
		power=3
		learnable=0
		block=25
		parry=25
		dodge=25
		parent
		list/attacktypes[]=list("Swing"=30,"Sweep"=15,"Swipe"=20,"Chop"=15,"Thrust"=20)
		composure="Indifferent"
		balance="Stable"
	icon='techniques.dmi'
	Click()
		var/text
		text+="\nComposure - [composure]"
		text+="\nBalance - [balance]"
		text+="\nSpeed - [GetSpeedStrength(speed)]"
		text+="\nPower - [GetPowerStrength(power)]"
		for(var/vv in list("Swing","Sweep","Swipe","Chop","Thrust"))
			text+="\n[vv] - [GetAttackPref(vv)]"
		usr.HelpDisplay("[name] ([suffix])","[desc]  With your attributes, you are [usr.getSkillProf(name)] \
		suited to this skill.[text]")

	proc/GetAttackPref(var/vv)
		if(vv in attacktypes)
			if(attacktypes[vv]>=50)
				return "Overwhelmingly Emphasized"
			else if(attacktypes[vv]>=40)
				return "Greatly Emphasized"
			else if(attacktypes[vv]>=30)
				return "Emphasized"
			else if(attacktypes[vv]>=20)
				return "Typically Used"
			else if(attacktypes[vv]>=10)
				return "Unfavored"
			else if(attacktypes[vv]>=0)
				return "Greatly Unfavored"
			else
				return "Unused"

	MouseDrop(over,Loc,nLoc,srccontrol,overcontrol,params)
		if(usr.GetStatusEffect("Knocked Out")) return 0
		if(over&&istype(over,/HUD/quickslot))
			over:addItem(src)
			return

	DblClick()
		..()
		if(usr&&istype(usr,/PC))
			usr:Enqueue(list(src))
	New()
		for(var/t in typesof(type))
			if(!locate(t))
				new t()
		suffix=name
		name=icon_state
		skillrefs[tag]=src
		if(realname) name=realname
		if(parent)
			name="[parent] - [name]"
		tag="skill_[name];[suffix]"
		var/icon/I1=new(icon,icon_state)
		var/icon/I2=new('skills.dmi',suffix)
		I1.Blend(I2,ICON_AND)
		icon=I1

		for(var/vv in list("Bladed","Blunt","Cleaving","Pole","Exotic","Thrown",\
			"DualWeap","Unarmed","LightWeap","MedWeap","HeavyWeap",\
			"LightArm","MedArm","HeavyArm","Unarmored",\
			"Block","Dodge","Parry"))
			if(!(vv in (skills["primary"]+skills["secondary"]+skills["average"])))
				if(!skills["weak"])
					skills["weak"]=new /list()
				skills["weak"]+=vv
	proc/Use(mob/MM)
		if(MM&&MM.technique!=src)
			var/obj/fx/abilityflash/NN=new(MM.loc)
			NN.Flick(icon,icon_state,MM.layer+1,MM.invisibility)
			MM.SwapTech(name)

	proc/getProf(mob/M)
		return 0.8+(0.1*M.getSkillLevel(name))


	proc/getRandAttack(mob/M)
		return locate("ability_[ability2path[pickweight(attacktypes)]]")

	proc/SkillWeight(skill)
		if(skill in skills["primary"])
			// These numbers should actually be relative to the level a given skill is at.
			return 1
		if(skill in skills["secondary"])
			return 0.75
		if(skill in skills["average"])
			return 0.5
		if(skill in skills["weak"])
			return 0.25
		else
			return 0

	// Untrained--Lower these proficencies later...
	Untrained
		desc="Untrained combat styles are representative of an unskilled warrior's typical combat behavior.  There \
			is little rhyme or reason to this combat method, but it is still effective enough for some."
		skills=list(\
			"primary"=list(),\
			"secondary"=list("Bladed","Cleaving","Blunt","Block","MedWeap"),\
			"average"=list("Bow","LightArm","MedArm","Pole","Parry","Dodge","LightWeap","HeavyWeap"),\
			"weak"=list("HeavyArm","Unarmored","Unarmed","Thrown","DualWeap"))
		parent="Untrained"
		Aggressive
			icon_state="Aggressive"
			speed=4
			power=6
			composure="Angered"
			balance="Stable"
			block=25
			parry=25
			dodge=10
			beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
		Defensive
			icon_state="Defensive"
			speed=6
			power=3
			composure="Calm"
			balance="Firm"
			block=40
			parry=40
			beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
		Balanced
			icon_state="Balanced"
			speed=5
			power=5
			composure="Indifferent"
			balance="Stable"
			block=35
			parry=30
			dodge=5
			abilities=list("2"=list(/def/ability/Stance/Dig_In),"3"=list(/def/ability/Strike/Lunge),"4"=list(/def/ability/Audible/Taunt),"5"=list(/def/ability/Strike/Charge),"6"=list(/def/ability/Strike/Shield_Bash),"7"=list(/def/ability/Stance/Heavy_Blows),"8"=list(/def/ability/Stance/Heroic_Stand))
			beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
// Pontran Sea Devil
	Sea_Devil/speed=0
	Sea_Devil/parent="Sea Devil"
	Sea_Devil/Ruthless
		icon_state="Ruthless"
		desc="Ruthless exemplifies the raw savagery of the Sea Devil technique with its focus on powerful cuts and cleaves."
		speed=4
		power=7
		composure="Indifferent"
		balance="Mobile"
		block=10
		parry=40
		dodge=35
		learnable=1
		skills=list(\
			"primary"=list("Bladed","Cleaving","LightWeap"),\
			"secondary"=list("Unarmored","Dodge","Parry","MedWeap","Thrown","DualWeap"),\
			"average"=list("Blunt","LightArm"))
		attacktypes=list("Swing"=30,"Sweep"=30,"Swipe"=15,"Chop"=25,"Thrust"=0)
		abilities=list("2"=list(/def/ability/Stance/Rapid_Strokes),"3"=list(/def/ability/Stance/Sea_Legs),\
			"4"=list(/def/ability/Strike/Whirlwind_Sweep),\
			"5"=list(/def/ability/Strike/Trip))
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	Sea_Devil/Heartless
		icon_state="Heartless"
		desc="Heartless exposes the cold, calculated side of the Sea Devil technique--a side oft forgotten to its hail of slices."
		speed=3
		power=6
		composure="Indifferent"
		balance="Mobile"
		block=10
		parry=45
		dodge=35
		learnable=1
		skills=list(\
			"primary"=list("Bladed","LightWeap","Parry","MedWeap"),\
			"secondary"=list("Polearm","Unarmored","Dodge","Thrown","DualWeap"),\
			"average"=list("Cleaving","Blunt","LightArm"))
		attacktypes=list("Swing"=25,"Sweep"=25,"Swipe"=20,"Chop"=20,"Thrust"=10)
		abilities=list("2"=list(/def/ability/Stance/Rapid_Strokes),"3"=list(/def/ability/Stance/Sea_Legs),\
			"4"=list(/def/ability/Strike/Whirlwind_Sweep),\
			"5"=list(/def/ability/Strike/Trip))
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	Sea_Devil/Boundless
		icon_state="Boundless"
		desc="Boundless explores the primal physicality of the Sea Devil technique when the body is conditioned as the weapon."
		speed=3
		power=6
		composure="Indifferent"
		balance="Mobile"
		block=10
		parry=30
		dodge=50
		learnable=1
		skills=list(\
			"primary"=list("Unarmed","Dodge","Unarmored"),\
			"secondary"=list("Blunt","Thrown"),\
			"average"=list("Bladed","Cleaving","Parry","LightArm","DualWeap","LightWeap","MedWeap"))
		attacktypes=list("Swing"=25,"Sweep"=25,"Swipe"=20,"Chop"=10,"Thrust"=20)
		abilities=list("2"=list(/def/ability/Stance/Rapid_Strokes),"3"=list(/def/ability/Stance/Sea_Legs),\
			"4"=list(/def/ability/Strike/Whirlwind_Sweep),\
			"5"=list(/def/ability/Strike/Trip))
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master


// Jyen
	Jyen/speed=0
	Jyen/parent="Jyen"
	Jyen/Honor
		icon_state="Honor"
		desc="Honor is the traditional Jyen duelist style; it focuses on two-weapon fighting with light bladed weapons \
			(usually Jyen swords).  Light or no armor makes dodging and parrying even more essential."
		speed=3
		power=5
		composure="Calm"
		balance="Mobile"
		block=10
		parry=50
		dodge=40
		learnable=1
		skills=list(\
			"primary"=list("Bladed","LightWeap","DualWeap","Unarmored","Dodge","Parry"),\
			"secondary"=list("LightArm"),\
			"average"=list("MedWeap","Cleaving","Blunt","Thrown"))
		attacktypes=list("Swing"=10,"Sweep"=5,"Swipe"=40,"Chop"=5,"Thrust"=40)
		abilities=list("2"=list(/def/ability/Stance/Rapid_Strokes),"3"=list(/def/ability/Stance/Stay_Lithe),\
			"4"=list(/def/ability/Audible/Taunt),"5"=list(/def/ability/Strike/Whirlwind_Sweep),\
			"6"=list(/def/ability/Strike/Trip),"7"=list(/def/ability/Stance/Heroic_Stand))
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	Jyen/Duty
		icon_state="Duty"
		desc="Duty is the combat style of choice amongst Ajyendari militias and mercenaries.  It is less focused than \
			Honor, but is more versatile as a result.  The medium-weight scimitars and heavy falchions of Ajyendar \
			are commonly used with this style; although wielding a single Jyen is unforgivable, using one of these \
			weapons, perhaps in combination with a shield, is fairly common."
		speed=4
		power=6
		composure="Calm"
		balance="Stable"
		block=40
		parry=40
		dodge=20
		learnable=1
		skills=list(\
			"primary"=list("Bladed","LightArm","MedWeap","Block"),\
			"secondary"=list("DualWeap","MedArm","Block","Cleaving","LightWeap","Parry","HeavyWeap"),\
			"average"=list("Unarmored","Unarmed","Dodge","Blunt"))
		attacktypes=list("Swing"=25,"Sweep"=5,"Swipe"=30,"Chop"=10,"Thrust"=30)
		abilities=list("2"=list(/def/ability/Stance/Rapid_Strokes),"3"=list(/def/ability/Stance/Stay_Lithe),\
			"4"=list(/def/ability/Audible/Taunt),"5"=list(/def/ability/Strike/Shield_Bash),\
			"6"=list(/def/ability/Strike/Trip),"7"=list(/def/ability/Stance/Heroic_Stand))
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	Jyen/Justice
		icon_state="Justice"
		desc="The existence of Justice is barely tolerated by many of Jyen's honorable followers, but its \
			adoption by the beloved vigilante organization They keeps its practice from becoming banned entirely.  \
			Justice combines the deft grace of Jyen with underhanded techniques borrowed from the criminal underworld."
		speed=3
		power=5
		composure="Calm"
		balance="Mobile"
		block=0
		parry=40
		dodge=40
		learnable=1
		skills=list(\
			"primary"=list("LightWeap","Unarmored","Dodge","Parry"),\
			"secondary"=list("Bladed","Blunt","LightArm","Thrown","Unarmed","DualWeap"),\
			"average"=list("Cleaving","MedWeap","MedArm"))
		attacktypes=list("Swing"=10,"Sweep"=5,"Swipe"=40,"Chop"=5,"Thrust"=40)
		abilities=list("2"=list(/def/ability/Stance/Rapid_Strokes),"3"=list(/def/ability/Stance/Stay_Lithe),\
			"4"=list(/def/ability/Audible/Taunt),"5"=list(/def/ability/Strike/Whirlwind_Sweep),\
			"6"=list(/def/ability/Strike/Trip),"7"=list(/def/ability/Stance/Heroic_Stand))
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	Jyen/LohrJyen
		icon_state="LohrJyen"
		desc="LohrJyen is a bastardization of traditional Jyen, created by the Lohrian during the Ajyendari \
			Civil Wars.  Though it is typically decried by Jyen duelists, it does maintain most of the same \
			stylings with unarmored, lightly armed combatants.  Its most distinctive difference is its \
			shift away from the matched weapon set preferred by traditional Jyen."
		speed=2
		power=5
		composure="Indifferent"
		balance="Mobile"
		block=0
		parry=30
		dodge=50
		learnable=1
		skills=list(\
			"primary"=list("LightWeap","Bladed","Unarmored","Dodge","Parry"),\
			"secondary"=list("LightArm","MedArm","Thrown","MedWeap","DualWeap"),\
			"average"=list("Cleaving","Blunt","Unarmed"))
		attacktypes=list("Swing"=15,"Sweep"=5,"Swipe"=40,"Chop"=5,"Thrust"=35)
		abilities=list("2"=list(/def/ability/Stance/Rapid_Strokes),"3"=list(/def/ability/Stance/Stay_Lithe),\
			"4"=list(/def/ability/Audible/Taunt),"5"=list(/def/ability/Strike/Whirlwind_Sweep),\
			"6"=list(/def/ability/Strike/Trip),"7"=list(/def/ability/Stance/Heroic_Stand))
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master


// Kastevlarn
	Kastevlarn/speed=0
	Kastevlarn/parent="Kastevlarn"
	Kastevlarn/Enforcer
		icon_state="Enforcer"
		desc="Enforcers are the iconic Steel Fist warriors.  Heavily armored, powerful, and tireless, they \
			are most at home in the thick of battle.  They are best equipped to handle multiple, unfocused \
			opponents than one-on-one engagement, but are formidable opponents, regardless."
		speed=6
		power=8
		composure="Indifferent"
		balance="Firm"
		block=30
		parry=30
		dodge=0
		learnable=1
		skills=list(\
			"primary"=list("HeavyArm","HeavyWeap","Blunt","Block"),\
			"secondary"=list("MedWeap","MedArm","Dodge","Bladed","Pole"),\
			"average"=list("LightArm","Cleaving","Unarmed","Parry","DualWeap"))
		attacktypes=list("Swing"=30,"Sweep"=30,"Swipe"=5,"Chop"=30,"Thrust"=5)
		abilities=list("2"=list(/def/ability/Stance/Heavy_Blows),"3"=list(/def/ability/Stance/Dig_In),\
			"4"=list(/def/ability/Stance/Heroic_Stand),"5"=list(/def/ability/Strike/Shield_Bash),\
			"6"=list(/def/ability/Strike/Whirlwind_Sweep),"7"=list(/def/ability/Strike/Trip))
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	Kastevlarn/Advancer
		icon_state="Advancer"
		desc="Advancers are the bravest members of the Steel Fist.  Deployed among the untrained ranks of \
			the army's footsoldiers, they push ever forward, even under the darkest conditions.  Their \
			endurance and skill is phenomenal, as they are able to move swiftly and nimbly about the \
			battlefield, even in heavy armor."
		speed=4
		power=8
		composure="Indifferent"
		balance="Mobile"
		block=5
		parry=40
		dodge=20
		learnable=1
		skills=list(\
			"primary"=list("HeavyArm","Dodge","Parry"),\
			"secondary"=list("Block","HeavyWeap","MedWeap","MedArm","Bladed","Blunt","LightArm","Thrown","DualWeap"),\
			"average"=list("Cleaving","Unarmed","Pole","Unarmored"))
		attacktypes=list("Swing"=40,"Sweep"=20,"Swipe"=10,"Chop"=25,"Thrust"=5)
		abilities=list("2"=list(/def/ability/Stance/Heavy_Blows),"3"=list(/def/ability/Stance/Dig_In),\
			"4"=list(/def/ability/Stance/Heroic_Stand),"5"=list(/def/ability/Strike/Shield_Bash),\
			"6"=list(/def/ability/Strike/Whirlwind_Sweep),"7"=list(/def/ability/Strike/Trip))
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	Kastevlarn/Fortress
		icon_state="Fortress"
		speed=7
		power=8
		composure="Indifferent"
		balance="Planted"
		block=80
		parry=10
		dodge=0
		learnable=1
		skills=list(\
			"primary"=list("HeavyArm","HeavyWeap","Pole","Block"),\
			"secondary"=list("MedWeap","MedArm","Blunt","Bladed","Parry"),\
			"average"=list("LightArm","Cleaving","Unarmed"))
		abilities=list("2"=list(/def/ability/Stance/Heavy_Blows),"3"=list(/def/ability/Stance/Dig_In),\
			"4"=list(/def/ability/Stance/Heroic_Stand),"5"=list(/def/ability/Strike/Shield_Bash),\
			"6"=list(/def/ability/Strike/Whirlwind_Sweep),"7"=list(/def/ability/Strike/Trip))
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	Kastevlarn/Behemoth
		icon_state="Behemoth"
		speed=8
		power=10
		composure="Indifferent"
		balance="Firm"
		block=10
		parry=10
		dodge=0
		learnable=1
		skills=list(\
			"primary"=list("HeavyArm","HeavyWeap","Blunt","Cleaving","Exotic"),\
			"secondary"=list("Pole","Bladed","Block","Parry","Unarmed"),\
			"average"=list("MedArm","MedWeap"))
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	Kastevlarn/Nail
		icon_state="Nail"
		speed=5
		power=7
		composure="Indifferent"
		balance="Stable"
		block=5
		parry=40
		dodge=20
		learnable=1
		skills=list(\
			"primary"=list("Bladed","Dodge","Parry"),\
			"secondary"=list("HeavyArm","MedWeap","HeavyWeap","MedArm","Blunt","LightArm","Thrown","DualWeap"),\
			"average"=list("Cleaving","Unarmed","Pole"))
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master



// Oceronian
	Oceronian/speed=0
	Oceronian/parent="Oceronian"
	Oceronian/Javric
		icon_state="Javric"
		speed=5
		power=6
		composure="Indifferent"
		balance="Firm"
		block=20
		parry=40
		dodge=20
		learnable=1
		skills=list(\
			"primary"=list("Pole","MedArm"),\
			"secondary"=list("Bladed","Parry","MedWeap","Block"),\
			"average"=list("Dodge","Bow","Cleaving","LightArm","HeavyArm","LightWeap","HeavyWeap"),\
			"weak"=list("Unarmored","Blunt","Unarmed","Thrown","DualWeap"))
		attacktypes=list("Swing"=20,"Sweep"=20,"Swipe"=15,"Chop"=5,"Thrust"=40)
		abilities=list("2"=list(/def/ability/Strike/Trip),"3"=list(/def/ability/Stance/Dig_In),\
			"4"=list(/def/ability/Strike/Lunge),"5"=list(/def/ability/Strike/Shield_Bash),\
			"6"=list(/def/ability/Strike/Whirlwind_Sweep),"7"=list(/def/ability/Stance/Heavy_Blows),\
			"8"=list(/def/ability/Stance/Heroic_Stand))
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	Oceronian/Andrinoran
		icon_state="Andrinoran"
		speed=5
		power=6
		composure="Indifferent"
		balance="Firm"
		block=20
		parry=40
		dodge=20
		learnable=1
		skills=list(\
			"primary"=list("Bladed","Parry"),\
			"secondary"=list("Block","Dodge","MedArm","MedWeap"),\
			"average"=list("Pole","Bow","Cleaving","LightArm","HeavyArm","LightWeap","HeavyWeap"),\
			"weak"=list("Unarmored","Blunt","Unarmed","Thrown","DualWeap"))
		abilities=list("2"=list(/def/ability/Strike/Charge),"3"=list(/def/ability/Stance/Dig_In),\
			"4"=list(/def/ability/Stance/Heavy_Blows),"5"=list(/def/ability/Strike/Shield_Bash),\
			"6"=list(/def/ability/Strike/Lunge),"7"=list(/def/ability/Stance/Heroic_Stand))
		attacktypes=list("Swing"=35,"Sweep"=15,"Swipe"=20,"Chop"=10,"Thrust"=20)
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master


// Wasted Talent
	Wasted_Talent/speed=0
	Wasted_Talent/parent="Wasted Talent"
	Wasted_Talent/High
		icon_state="High"
		speed=5
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	Wasted_Talent/Low
		icon_state="Low"
		speed=8
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master

// Ahn-zhi
/*	Ahn_zhi
		icon_state="Ahn-zhi"
		speed=5
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master*/

// Whatever the Enlightened use

// That Relforsian style


// Sevidic

// Volethic

// Qsor


// Beast techniques (non-learnable)
	Beast
		speed=0
		parent="Beast"
		skills=list(\
			"primary"=list(),\
			"secondary"=list("Bladed","Cleaving","Blunt","Block","MedWeap"),\
			"average"=list("Bow","LightArm","MedArm","Pole","Parry","Dodge","LightWeap","HeavyWeap"),\
			"weak"=list("HeavyArm","Unarmored","Unarmed","Thrown","DualWeap"))
		Agile
			icon_state="Agile"
			dodge=50
			speed=3
			beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
		Dog
			icon_state="Dog"
			speed=3
			power = 4
			block=0
			parry=0
			dodge=40
			list/attacktypes[]=list("Swing"=0,"Sweep"=0,"Swipe"=60,"Chop"=0,"Thrust"=40)
			composure="Angered"
			balance="Stable"
			abilities=list("1"=list(/def/ability/Audible/Growl),"2"=list(/def/ability/Strike/Pounce))
			beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master



