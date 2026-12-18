E/weapon
	wornon=list("ritem","weapon")
	sec_clr="dark brown"
	var/prof="Bladed"
	var/damagetype="Slashing"
	wt="LightWeap"
	abilitymods=list("Swing"=3,"Sweep"=4,"Swipe"=2,"Chop"=4,"Thrust"=2)
	strength=1
	speed=0

	FindInText(msg)
		if(findtext(msg,filterpunctuation(lowertext("[material] [name]"))))
			return 2
		else if(findtext(msg,filterpunctuation(lowertext(name))))
			return 1
		return 0
	Update_Suffix()
		suffix=""
		if(wt=="LightWeap")
			suffix="Light "
		else if(wt=="MedWeap")
			suffix="Medium "
		else if(wt=="HeavyWeap")
			suffix="Heavy "
		var/obj/skill/S=locate("skill_[prof];proficient")
		if(!S) suffix+="Weapon"
		else
			suffix+="[copytext(S.name,1,length(S.name))]"

	dagger
		icon='dagger.dmi';icon_state="dagger"
		desc = "This simple dagger is a subtle weapon for quickly and quietly dealing with unknowing victims."
		worth=5
		abilitymods=list("Swing"=2,"Sweep"=1,"Swipe"=3,"Chop"=1,"Thrust"=3)
		strength=1
		speed=0
		damagetype="Piercing"
		Iron{name="iron dagger";material="iron"}
		Steel{name="steel dagger";material="steel"}
		Silver{name="silver dagger";material="silver";sec_clr="gray"}
	shortsword
		icon='shortsword.dmi';icon_state="shortsword"
		desc="Smaller than a longsword, the shortsword's similar, but more discreet design is favored by thieves and \
			assassins in a fight."
		worth=15
		abilitymods=list("Swing"=2,"Sweep"=2,"Swipe"=3,"Chop"=2,"Thrust"=3)
		strength=2
		speed=1
		Iron{name="iron shortsword";material="iron"}
		Steel{name="steel shortsword";material="steel"}
		Silver{name="silver shortsword";material="silver";sec_clr="gray"}
	jyen
		icon='jyen.dmi';icon_state="jyen"
		desc = "Jyen are the traditional dueling swords of Ajyendar.  This is a fairly standard Jyen, but \
			it is still keenly designed for rapid thrusts and slashes.  Of course, it isn't a true Jyen without a mate."
		worth=100
		abilitymods=list("Swing"=3,"Sweep"=2,"Swipe"=5,"Chop"=2,"Thrust"=5)
		strength=3
		speed=0
		damagetype="Piercing"
		Steel{name="steel Jyen";material="steel"}
		Silver{name="silver Jyen";material="silver";sec_clr="gray"}
	war_Jyen
		icon='warjyen.dmi';icon_state="jyen"
		desc = "Jyen are the traditional dueling swords of Ajyendar, but this is a medium-weight War Jyen \
		intended for military use.  Of course, it isn't a true Jyen without a mate."
		worth=120
		abilitymods=list("Swing"=4,"Sweep"=2,"Swipe"=5,"Chop"=2,"Thrust"=4)
		strength=4
		speed=1
		material="iron"
		wt="MedWeap"
		damagetype="Piercing"
		Steel{name="steel war Jyen";material="steel"}
		Silver{name="silver war Jyen";material="silver";sec_clr="gray"}
	LohrJyen
		icon='lohrjyen.dmi';icon_state="jyen"
		desc = "Jyen are the traditional dueling swords of Ajyendar, but this LohrJyen \
			is considered a travesty by most such duelists.  Though finely crafted, this \
			weapon is balanced differently from a traditional Jyen, and should not be handled \
			as such.  Use it singularly or match it with a non-Jyen to get the most out of it."
		worth=110
		material="iron"
		abilitymods=list("Swing"=4,"Sweep"=3,"Swipe"=5,"Chop"=3,"Thrust"=6)
		strength=3
		speed=1
		damagetype="Piercing"
		Steel{name="steel LohrJyen";material="steel"}
		Silver{name="silver LohrJyen";material="silver";sec_clr="gray"}
	OCJyen
		icon='OCJyen.dmi';icon_state="jyen"
		desc = "Jyen are the traditional dueling swords of Ajyendar, but this example bears the \
			hallmarks of Orecrestian design.  Likely crafted in or around the city of Ladrao, \
			this weapon was designed for an Ajyendari market that had grown accustomed to \
			Orecrestian sensibilities."
		worth=110
		material="iron"
		abilitymods=list("Swing"=3,"Sweep"=2,"Swipe"=6,"Chop"=3,"Thrust"=4)
		strength=3
		speed=0
		damagetype="Piercing"
		Steel{name="steel Ladraos Jyen";material="steel";sec_clr="gold"}
		Silver{name="silver Ladraos Jyen";material="silver";sec_clr="gold"}
	jyenfalchion
		icon='jyenfalchion.dmi'
		xdiff=3
		//abilitymods=list("Swing"=100,"Sweep"=200,"Swipe"=300,"Chop"=400,"Thrust"=500)
		wt="HeavyWeap";icon_state="falchion"
		wornon=list("ritem","nodualwield","weapon")
		worth=100
		desc = "This Ajyendari falchion is a finely-crafted blade wielded primarily by militia and bandits.  Its weight and awkward \
			balance make it unsuitable for Jyen dueling, but these are still surprisingly common in Ajyendar, being more \
			practical than Jyen in application, if not in design."
		abilitymods=list("Swing"=4,"Sweep"=6,"Swipe"=1,"Chop"=8,"Thrust"=2)
		strength=3
		speed=4
		Iron{name="iron Ajyendari falchion";material="iron";sec_clr="black"}
		Steel{name="steel Ajyendari falchion";material="steel";sec_clr="dark gray"}
		Silver{name="silver Ajyendari falchion";material="silver";sec_clr="gold"}
	GenFalchion
		icon='genfalchion.dmi'
		xdiff=3
		//abilitymods=list("Swing"=100,"Sweep"=200,"Swipe"=300,"Chop"=400,"Thrust"=500)
		wt="HeavyWeap";icon_state="falchion"
		wornon=list("ritem","nodualwield","weapon")
		worth=80
		desc = "This Genbuktani falchion is a rough, heavy blade."
		abilitymods=list("Swing"=4,"Sweep"=6,"Swipe"=1,"Chop"=8,"Thrust"=2)
		strength=3
		speed=4
		Iron{name="iron Genbuktani falchion";material="iron";sec_clr="black"}
		Steel{name="steel Genbuktani falchion";material="steel";sec_clr="dark gray"}
	sarmolok
		icon='sarmolok.dmi';wt="HeavyWeap";icon_state="sarmolok";sec_clr="black"
		desc = "This time-honored double-bladed Sartoxian sword has seen a recent surge in surface popularity through its adoption in \
			the Darodinese Imperial ranks.  The very materials of this weapon (not to mention the lack of markings) reveal this particular \
			blade to be surface-wrought."
		worth=75
		abilitymods=list("Swing"=4,"Sweep"=4,"Swipe"=2,"Chop"=4,"Thrust"=2,"Disarm"=5)
		strength=2
		speed=3
		Iron{name="iron sarmolok";material="iron"}
		Steel{name="steel sarmolok";material="steel"}
		Silver{name="silver sarmolok";material="silver";sec_clr="gray"}
	PonCutlass
		icon='PonCutlass.dmi';wt="LightWeap";icon_state="cutlass"
		desc="The Pontran cutlass is a stubby, but light backsword; it is a hardy, practical weapon prized by Pontran sailors."
		worth=30
		abilitymods=list("Swing"=4,"Sweep"=3,"Swipe"=3,"Chop"=3,"Thrust"=2)
		strength=2
		speed=2
		Iron{name="iron Pontran cutlass";material="iron"}
		Steel{name="steel Pontran cutlass";material="steel"}
		Silver{name="silver Pontran cutlass";material="silver";sec_clr="gray"}

	PonSaber
		icon='PonSaber.dmi';wt="MedWeap";icon_state="saber"
		desc="The Pontran saber is an elegantly curved backsword wielded by serious Pontran duelists and captains."
		worth=75
		abilitymods=list("Swing"=4,"Sweep"=4,"Swipe"=3,"Chop"=4,"Thrust"=2)
		strength=2
		speed=2
		Iron{name="iron Pontran saber";material="iron"}
		Steel{name="steel Pontran saber";material="steel"}
		Silver{name="silver Pontran saber";material="silver";sec_clr="gold"}
	longsword
		icon='longsword.dmi';wt="MedWeap";icon_state="longsword"
		desc="The longstanding staple of most militias and vagabonds alike, this particular longsword is of no remarkable \
			make or origin--perfect for most members of either group."
		worth=30
		abilitymods=list("Swing"=4,"Sweep"=4,"Swipe"=3,"Chop"=3,"Thrust"=3)
		strength=2
		speed=2
		Iron{name="iron longsword";material="iron"}
		Steel{name="steel longsword";material="steel"}
		Silver{name="silver longsword";material="silver";sec_clr="gray"}
	RelLongsword
		icon='RelLongsword.dmi';wt="MedWeap";icon_state="longsword"
		name="Relforsian longsword"
		desc="The toothed Relforsian longsword features a couple of large, \
		prominently stylized teeth, but they are often also serated down the length \
		with smaller teeth for cutting rope.  The weapon is awkwardly weighted for \
		thrusting, but is still versatile."
		worth=30
		abilitymods=list("Swing"=4,"Sweep"=4,"Swipe"=2,"Chop"=5,"Thrust"=2)
		strength=2
		speed=2
		Iron{name="iron Relforsian longsword";material="iron"}
		Steel{name="steel Relforsian longsword";material="steel"}
		Silver{name="silver Relforsian longsword";material="silver";sec_clr="gray"}
	RelBroadsword
		icon='RelBroadsword.dmi';wt="MedWeap";icon_state="longsword"
		name="Relforsian broadsword"
		desc="The Relforsian broadsword was inspired by the common Orecrestian \
		broadsword.  The trade and alliances between these nations has \
		produced many similar tastes."
		worth=30
		abilitymods=list("Swing"=3,"Sweep"=5,"Swipe"=2,"Chop"=5,"Thrust"=2)
		strength=3
		speed=3
		Iron{name="iron Relforsian broadsword";material="iron"}
		Steel{name="steel Relforsian broadsword";material="steel"}
		Silver{name="silver Relforsian broadsword";material="silver";sec_clr="gray"}
	OCBroadsword
		icon='OCBroadsword.dmi';wt="MedWeap";icon_state="longsword"
		name="Orecrestian broadsword"
		desc="The Orecrestian broadsword is a hardy medium blade favored by \
		many Orecrestian warriors."
		worth=30
		abilitymods=list("Swing"=4,"Sweep"=5,"Swipe"=2,"Chop"=5,"Thrust"=1)
		strength=3
		speed=3
		Iron{name="iron Orecrestian broadsword";material="iron"}
		Steel{name="steel Orecrestian broadsword";material="steel"}
		Silver{name="silver Orecrestian broadsword";material="silver";sec_clr="gray"}
	bastard_sword
		icon='bastardsword.dmi'
		xdiff=3
		wt="HeavyWeap";icon_state="bastard sword"
		wornon=list("ritem","nodualwield","weapon")
		worth=75
		desc = "The bastard sword falls into an awkward range between unwieldy one-handed to relatively light two-handed weapons, \
			but many appreciate its singular heft-over-balance quality, even in traditional sword and shield combat."
		abilitymods=list("Swing"=4,"Sweep"=5,"Swipe"=2,"Chop"=4,"Thrust"=3)
		strength=3
		speed=3
		Iron{name="iron bastard sword";material="iron"}
		Steel{name="steel bastard sword";material="steel"}
		Silver{name="silver bastard sword";material="silver";sec_clr="gray"}
	scimitar
		icon='scimitar.dmi';wt="MedWeap";icon_state="scimitar"
		worth=50
		desc = "The scimitar is a single-bladed, viciously curved sword preferred by many mercenaries and military divisions for \
			its unique balance and range of tailored designs, but eschewed by most outstanding armies for its individualistic \
			nature and the specialized training it often requires."
		abilitymods=list("Swing"=4,"Sweep"=4,"Swipe"=3,"Chop"=3,"Thrust"=2)
		strength=2
		speed=1
		Iron{name="iron scimitar";material="iron"}
		Steel{name="steel scimitar";material="steel"}
		Silver{name="silver scimitar";material="silver";sec_clr="gray"}
	warcleaver
		icon='Cleaver.dmi';wt="HeavyWeap";prof="Cleaving";icon_state="cleaver"
		xdiff=3
		worth=40
		desc = "This war cleaver is an imitation of those carried into battle by many Blood Spawn during the early years of \
			the Generational War.  In the following years, these weapons were often preferred by those trained with cleaving \
			weapons, such as axes, who wished to better transfer that skill to swordplay."
		abilitymods=list("Swing"=3,"Sweep"=5,"Swipe"=0,"Chop"=5,"Thrust"=0)
		strength=5
		speed=5
		damagetype="Cleaving"
		Iron{name="iron war cleaver";material="iron"}
		Steel{name="steel war cleaver";material="steel"}
		Silver{name="silver war cleaver";material="silver";sec_clr="gray"}
	darcleaver
		icon='DarCleaver.dmi';wt="HeavyWeap";prof="Cleaving";icon_state="cleaver"
		xdiff=3
		worth=80
		desc = "The heavily forested regions of the mountainous empire of Darodin began issuing these special war cleavers \
			to their militias sometime during the Generational War.  Though the idea was stolen from the Blood Spawn they \
			fought, the weapon was found to be fairly effective in the hands of local conscripts who had only ever chopped wood before."
		abilitymods=list("Swing"=4,"Sweep"=6,"Swipe"=0,"Chop"=6,"Thrust"=0)
		strength=4
		speed=4
		damagetype="Cleaving"
		Iron{name="iron Darodinese cleaver";material="iron";sec_clr="black"}
		Steel{name="steel Darodinese cleaver";material="steel";sec_clr="black"}
		Silver{name="silver Darodinese cleaver";material="silver";sec_clr="black"}
	PonMachete
		icon='PonMachete.dmi';prof="Cleaving";icon_state="machete"
		worth=10
		desc="This Pontran machete is a requirement of the untamed jungles of Pontra and the Delgades, but it's undoubtedly seen other uses."
		abilitymods=list("Swing"=3,"Sweep"=2,"Swipe"=2,"Chop"=3,"Thrust"=1)
		strength=3
		speed=2
		damagetype="Cleaving"
		Iron{name="iron Pontran machete";material="iron"}
		Steel{name="steel Pontran machete";material="steel"}
		Silver{name="silver Pontran machete";material="silver"}
	mace
		icon='mace.dmi';wt="MedWeap";prof="Blunt";icon_state="mace"
		worth=30
		desc = "The mace is a typical bludgeoning weapon employed by many militaries.  This particular mace features thin, \
			armor-penatrating flanges."
		abilitymods=list("Swing"=4,"Sweep"=5,"Swipe"=1,"Chop"=4,"Thrust"=0)
		strength=3
		speed=2
		damagetype="Blunt"
		Iron{name="iron mace";material="iron"}
		Steel{name="steel mace";material="steel"}
		Silver{name="silver mace";material="silver";sec_clr="gray"}
	fist_mace
		icon='fistmace.dmi';wt="HeavyWeap";prof="Blunt";icon_state="fist"
		worth=75
		desc = "The Fist mace is the iconic weapon of the Steel Fist army.  Though the Steel Fist train with a variety of \
			heavy weapons, this is their most well known.  It features a thicker core shaft of iron beneath a heavy steel \
			flanged head to produce a heftier blow than other, typically wood-shafted maces."
		abilitymods=list("Swing"=5,"Sweep"=6,"Swipe"=1,"Chop"=5,"Thrust"=2)
		strength=2
		speed=2
		damagetype="Blunt"
		Steel{name="steel Fist";material="steel"}
	morningstar
		icon='morningstar.dmi';wt="HeavyWeap";prof="Blunt";icon_state="morningstar"
		worth=40
		desc = "The morningstar is a variety of mace with outward radiating spikes.  This particular morningstar features a \
			spike-deformed surface, as opposed to a true spherical surface with attached spikes."
		abilitymods=list("Swing"=4,"Sweep"=5,"Swipe"=2,"Chop"=4,"Thrust"=1)
		strength=4
		speed=3
		damagetype="Blunt"
		Iron{name="iron morningstar";material="iron"}
		Steel{name="steel morningstar";material="steel"}
		Silver{name="silver morningstar";material="silver";sec_clr="gray"}
	virago
		icon='virago.dmi';prof="Blunt";icon_state="virago"
		worth=30
		desc = "The virago is a lighter, thinner, elongated morning star.  The head is slimmer and the core is of a lighter wood than normally seen in \
			maces, but this all makes the virago more accessible to nimbler warriors who don't appreciate the unwieldy weight of \
			more traditional maces."
		abilitymods=list("Swing"=3,"Sweep"=4,"Swipe"=2,"Chop"=3,"Thrust"=1)
		strength=2
		speed=2
		damagetype="Blunt"
		Iron{name="iron virago";material="iron"}
		Steel{name="steel virago";material="steel"}
		Silver{name="silver virago";material="silver";sec_clr="gray"}
	/*club
		min=1;max=3;wt="MedWeap";prof="Blunt";icon_state="club"
		pri_clr="brown"
	reinforced_club
		min=2;max=4;wt="HeavyWeap";prof="Blunt";icon_state="reinforced club"
		Iron{name="iron-bound club";material="iron"}
		Steel{name="steel-bound club";material="steel"}
		Silver{name="silver-bound club";material="silver";sec_clr="gray"}
	flail
		min=1;max=5;wt="HeavyWeap";prof="Blunt";icon_state="flail"
		Iron{name="iron flail";material="iron"}
		Steel{name="steel flail";material="steel"}
		Silver{name="silver flail";material="silver";sec_clr="gray"}*/
	hatchet
		icon='hatchet.dmi';prof="Cleaving";icon_state="hatchet"
		worth=10
		desc="The hatchet was initially conceived as a simple chopping tool, but it still has plenty of combat potential, \
			both as a melee and throwing weapon."
		abilitymods=list("Swing"=3,"Sweep"=3,"Swipe"=4,"Chop"=3,"Thrust"=0)
		strength=2
		speed=1
		damagetype="Cleaving"
		Iron{name="iron hatchet";material="iron"}
		Steel{name="steel hatchet";material="steel"}
		Silver{name="silver hatchet";material="silver";sec_clr="gray"}
	PonHatchet
		icon='PonHatchet.dmi';prof="Cleaving";icon_state="hatchet"
		worth=10
		desc="This Pontran hatchet is heftier than a traditional hatchet, built as a multi-purpose tool for both ship maintenance and defense."
		abilitymods=list("Swing"=3,"Sweep"=4,"Swipe"=3,"Chop"=4,"Thrust"=0)
		strength=2
		speed=2
		damagetype="Cleaving"
		Iron{name="iron Pontran hatchet";material="iron"}
		Steel{name="steel Pontran hatchet";material="steel"}
		Silver{name="silver Pontran hatchet";material="silver"}
	battleaxe
		icon='battleaxe.dmi';wt="MedWeap";prof="Cleaving";icon_state="battleaxe"
		name="battle axe"
		desc="The battleaxe is the natural evolution of a wood axe in times of war."
		abilitymods=list("Swing"=4,"Sweep"=4,"Swipe"=3,"Chop"=4,"Thrust"=1)
		strength=3
		speed=3
		damagetype="Cleaving"
		Iron{name="iron battleaxe";material="iron"}
		Steel{name="steel battleaxe";material="steel"}
		Silver{name="silver battleaxe";material="silver";sec_clr="gray"}
	waraxe
		icon='waraxe.dmi';wt="HeavyWeap";prof="Cleaving";icon_state="war axe"
		name="war axe"
		desc="The war axe is a heavy double-headed axe and, unlike most axes, serves little practical purpose \
			outside of war."
		wornon=list("ritem","litem","weapon")
		abilitymods=list("Swing"=5,"Sweep"=7,"Swipe"=2,"Chop"=7,"Thrust"=2)
		strength=5
		speed=5
		damagetype="Cleaving"
		Iron{name="iron war axe";material="iron"}
		Steel{name="steel war axe";material="steel"}
		Silver{name="silver war axe";material="silver";sec_clr="gray"}
	warhammer
		icon='warhammer.dmi';wt="HeavyWeap";prof="Blunt";icon_state="warhammer"
		desc="This plain warhammer is an unbalanced weapon capable of dealing tremendous force."
		abilitymods=list("Swing"=4,"Sweep"=5,"Swipe"=3,"Chop"=4,"Thrust"=0)
		strength=2
		speed=3
		damagetype="Blunt"
		Iron{name="iron warhammer";material="iron"}
		Steel{name="steel warhammer";material="steel"}
		Silver{name="silver warhammer";material="silver";sec_clr="gray"}
	spear
		icon='spear.dmi';wt="MedWeap";prof="Pole";icon_state="spear"
		wornon=list("ritem","nodualwield","weapon")
		worth=30
		desc="This plain spear is a simple, straight wooden pole with a sharpened metal spearhead for thrusting.  \
			Spears provide a greater combative range and typically take advantage of an opponent's weight and momentum."
		abilitymods=list("Swing"=3,"Sweep"=3,"Swipe"=3,"Chop"=1,"Thrust"=6)
		strength=2
		speed=2
		damagetype="Piercing"
		Iron{name="iron spear";material="iron"}
		Steel{name="steel spear";material="steel"}
		Silver{name="silver spear";material="silver";sec_clr="gray"}
	Orecrestian_spear
		icon='OCspear.dmi';wt="MedWeap";prof="Pole";icon_state="spear"
		wornon=list("ritem","nodualwield","weapon")
		worth=60
		desc="This spear was popularized by Javre Oceron in the days of Orecrest Former, and it has served as a mainstay \
			of the Orecrestian military ever since.  The Orecrestian stylings served not only as decoration, but were \
			used to catch the visciously curved blades of the Laserak."
		abilitymods=list("Swing"=3,"Sweep"=3,"Swipe"=3,"Chop"=1,"Thrust"=6,"Pro_Parry"=5)
		strength=3
		speed=3
		damagetype="Piercing"
		Steel{name="steel Orecrestian spear";material="steel"}
		Silver{name="silver Orecrestian spear";material="silver";sec_clr="gray"}
		Oceronian
			worth=100;name="Oceronian spear";material="steel";sec_clr="black"
			desc="This spear was popularized by Javre Oceron in the days of Orecrest Former, and it has served as a mainstay \
			of the Orecrestian military ever since.  The Orecrestian stylings served not only as decoration, but were \
			used to catch the visciously curved blades of the Laserak.  This particular variety bears the markings of \
			House Oceron."
	RelSpear
		icon='Relspear.dmi';wt="MedWeap";prof="Pole";icon_state="spear"
		wornon=list("ritem","nodualwield","weapon")
		worth=45
		desc="This Relforsian spear features the diamond patterns typical of most \
		products of Relforsia."
		abilitymods=list("Swing"=4,"Sweep"=3,"Swipe"=4,"Chop"=2,"Thrust"=5)
		strength=2
		speed=2
		damagetype="Piercing"
		Steel{name="steel Relforsian spear";material="steel"}
		Silver{name="silver Relforsian spear";material="silver";sec_clr="gray"}

	staff
		icon='staff.dmi';wt="LightWeap";prof="Pole";icon_state="staff"
		wornon=list("ritem","litem","weapon")
		pri_clr="brown"
		worth=5
		damagetype="Blunt"
		desc="A long, straight shaft of hardwood, approximately 5 to 6 feet long."
		abilitymods=list("Swing"=2,"Sweep"=2,"Swipe"=2,"Chop"=2,"Thrust"=2)
		strength=1
		speed=2
	/*scythe
		min=3;max=7;wt="MedWeap";prof="Exotic";icon_state="scythe"
		wornon=list("ritem","litem","weapon")
		Iron{name="iron scythe";material="iron"}
		Steel{name="steel scythe";material="steel"}
		Silver{name="silver scythe";material="silver";sec_clr="gray"}
	pitchfork
		min=3;max=4;wt="MedWeap";prof="Pole";icon_state="pitchfork"
		wornon=list("ritem","litem","weapon")
		Iron{name="iron pitchfork";material="iron"}
		Steel{name="steel pitchfork";material="steel"}
		Silver{name="silver pitchfork";material="silver";sec_clr="gray"}*/
	halberd
		icon='halberd.dmi';wt="HeavyWeap";prof="Pole";icon_state="halberd"
		wornon=list("ritem","litem","weapon")
		worth=50
		desc="This standard halberd is a heavy polearm created for a wider variety of attack strategies.  Halberd \
			designs often feature speared tips, hooked blades, and axe-like heads."
		abilitymods=list("Swing"=3,"Sweep"=4,"Swipe"=3,"Chop"=5,"Thrust"=4,"Trip"=5)
		strength=4
		speed=4
		damagetype="Piercing"
		Iron{name="iron halberd";material="iron"}
		Steel{name="steel halberd";material="steel"}
		Silver{name="silver halberd";material="silver";sec_clr="gray"}
	Duskanwaraxe
		icon='DuskanWaraxe.dmi';wt="HeavyWeap";prof="Cleaving";icon_state="waraxe"
		wornon=list("ritem","litem","weapon")
		worth=80
		desc="The Duskan waraxe is the product of years of Duskan incursion over the forested mountains dividing Ceslin \
			from Moeris.  Designed to both cleave foes and carve through the thick wilderness, this weapon was also \
			well-received in Darodin, where the axe was already a long-standing military staple."
		name="steel Duskan waraxe"
		material="steel"
		abilitymods=list("Swing"=5,"Sweep"=8,"Swipe"=1,"Chop"=8,"Thrust"=2)
		strength=5
		speed=6
		damagetype="Piercing"
	SFhalberd
		icon='SFhalberd.dmi';wt="HeavyWeap";prof="Pole";icon_state="halberd"
		wornon=list("ritem","litem","weapon")
		worth=100
		desc="The Steel Fist halberd is the natural re-application of the Duskan waraxe toward Kastevlarn practicality.  \
			The result is significantly heavier than traditional halberds, perfect for those Fortress units who prefer heft to \
			maneuverability."
		name="Steel Fist halberd"
		material="steel"
		ter_clr="silver"
		abilitymods=list("Swing"=3,"Sweep"=6,"Swipe"=1,"Chop"=7,"Thrust"=4,"Trip"=5)
		strength=5
		speed=5
		damagetype="Piercing"
