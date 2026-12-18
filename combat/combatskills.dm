// Base combat skills
obj/skill/combat
	// Weapon weights
	icon='combatskills.dmi'
	layer=99.5
	LightWeap
		realname="Light Weapons"
		icon_state="LightWeap"
		governed=list("dexterity"=75,"strength"=25)
		desc="Light weapons skill is used to determine your ability with daggers, shortswords, whips, hatchets, saps, \
		and other light-weight weapons; it is dependent primarily upon your dexterity and to a lesser extent on strength."
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	MedWeap
		realname="Medium Weapons"
		icon_state="MedWeap"
		governed=list("dexterity"=50,"strength"=50)
		desc="Medium weapons skill is used to determine your ability with longswords, spears, warhammers, battle axes, \
		and other medium-weight weapons; it is equally dependent upon strength and dexterity."
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	HeavyWeap
		realname="Heavy Weapons"
		icon_state="HeavyWeap"
		governed=list("strength"=75,"dexterity"=25)
		desc="Heavy weapons skill is used to determine your ability with greatswords, halberds, flails, war axes, \
		and other heavy-weight weapons; it is dependent primarily upon your strength and to a lesser extent on dexterity."
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	Unarmed
		icon_state="Unarmed"
		governed=list("strength"=50,"dexterity"=50)
		desc="Unarmed represents your hand-to-hand capabilities and is based equally upon strength and dexterity."
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	// Weapon types
	BladedWeap
		realname="Bladed Weapons"
		icon_state="Bladed"
		governed=list("dexterity"=50,"strength"=50)
		desc="Bladed weapons include daggers, longswords, greatswords, and other members of the sword family; \
		their use is predominately determined by dexterity and strength."
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	CleavingWeap
		realname="Cleaving Weapons"
		icon_state="Cleaving"
		governed=list("strength"=60,"dexterity"=40)
		desc="Cleaving weapons include hatchets, battle axes, war axes, and cleavers; their use is predominately \
		determined by strength slightly moreso than dexterity."
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	BluntWeap
		realname="Blunt Weapons"
		icon_state="Blunt"
		governed=list("strength"=80,"dexterity"=20)
		desc="Blunt weapons include saps, clubs, morningstars, warhammers, maces, and flails; their use is \
		predominately determined by strength much moreso than dexterity."
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	PoleWeap
		realname="Polearms"
		icon_state="Pole"
		governed=list("dexterity"=60,"strength"=40)
		desc="Polearms include staves, spears, ranseurs, glaives, halberds, and lances; their use is predominately \
		determined by dexterity slightly moreso than strength."
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	ThrownWeap
		realname="Thrown Weapons"
		icon_state="Thrown"
		governed=list("dexterity"=55,"strength"=35,"luck"=10)
		desc="Thrown weapons include throwing knives/daggers/axes, chakram, and javalins; their use is predominately \
		determined by dexterity moreso than strength."
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	ExoticWeap
		realname="Exotic Weapons"
		icon_state="Exotic"
		governed=list("dexterity"=30,"strength"=30,"creativity"=30,"luck"=10)
		desc="Exotic weapons include whips, chainwhips, sectioned staves, hooks, and other weapons that don't \
		fall directly into the more traditional categories.  In general, their use is determined by a combination \
		of strength, dexterity, and creativity."
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	BowWeap
		realname="Bows"
		icon_state="Bow"
		governed=list("dexterity"=70,"strength"=20,"luck"=10)
		desc="Bows includes traditional short and longbows (simple and composite), as well as crossbows; their use \
		is predominately determined by dexterity much moreso than strength."
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master

	// Weapon configuration
	/*SingleWeap
		realname="Single Weapon"
		icon_state="SingleWeap"
		governed=list("dexterity"=50,"strength"=50)
		desc="Single Weapon governs your proficiency when fighting with only one weapon.  It is based upon equal \
		parts strength and dexterity."
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master*/
	DualWeap
		realname="Dual Weapons"
		icon_state="DualWeap"
		governed=list("dexterity"=50,"awareness"=30,"strength"=10,"luck"=10)
		desc="Dual Weapons alters your proficiency when fighting with two weapons; this more difficult arrangement \
		requires a greater amount of dexterity and awareness than strength."
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master

	// Defensive skills
	Block
		icon_state="Block"
		governed=list("strength"=40,"dexterity"=25,"awareness"=25,"luck"=10)
		desc="Block determines your proficiency with a shield and ability to deflect incoming attacks with one.  It \
		is dependent upon strength and to a lesser extent upon dexterity."
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	Parry
		icon_state="Parry"
		governed=list("dexterity"=35,"strength"=20,"awareness"=35,"luck"=10)
		desc="Parry determines your ability to deflect incoming attacks with your own weapon.  It is dependent upon \
		dexterity and awareness, and to a lesser extent upon strength."
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	Dodge
		icon_state="Dodge"
		governed=list("dexterity"=50,"awareness"=25,"luck"=25)
		desc="Dodge determines your ability to evade incoming attacks.  It is largely dependent upon dexterity with \
		some awareness and a little luck."
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	LightArm
		realname="Light Armor"
		icon_state="LightArm"
		governed=list("dexterity"=70,"constitution"=20,"luck"=10)
		desc="Light armor determines your capability in hide, leather, and lighter chain armors; it is dependent \
		primarily upon your dexterity and less upon constitution."
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	MedArm
		realname="Medium Armor"
		icon_state="MedArm"
		governed=list("dexterity"=40,"constitution"=40,"strength"=10,"luck"=10)
		desc="Medium armor determines your capability in chain- and scale-mail armors; it is dependent \
		equally upon your dexterity and constitution."
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	HeavyArm
		realname="Heavy Armor"
		icon_state="HeavyArm"
		governed=list("constitution"=55,"strength"=20,"dexterity"=15,"luck"=10)
		desc="Heavy armor determines your capability in plate-mail, full plate, and other cumbersome armors; it is dependent \
		primarily upon constitution and to a lesser extent upon dexterity and strength."
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
	Unarmored
		icon_state="Unarmored"
		governed=list("dexterity"=33,"constitution"=33,"luck"=33)
		desc="Unarmored determines your ability to sustain damage while out of armor; it is equally dependent upon \
		dexterity, constitution, and luck."
		beginner;novice;proficient;noteworthy;professional;distinguished;exceptional;master;grand_master
