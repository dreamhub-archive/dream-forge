obj/G/raw/ingredient
	plant
		icon='plantmaterials.dmi'
		shinder_leaves
			icon_state="leaves"
			statusprops = list("Healing" = 5)
			//statusprops = list("Status:Stamina" = -10, "Status:Mood" = -10,"Status:Intoxication"=-10)
			physicalprops = list("Scent" = list("smokey scent",FAINT),"Taste" = list("bitter taste",FAINT))
			pri_clr = "light green"
		shinder_sap
			icon_state="sap"
			statusprops = list("Healing" = 8,"Stimulated" = 3,"Disoriented" = 5)
			//statusprops = list("Status:Stamina" = -10, "Status:Mood" = -10,"Status:Intoxication"=-10)
			physicalprops = list("Scent" = list("smokey scent",MILD),"Taste" = list("bittersweet taste",SUBSTANTIAL))
			pri_clr = "white"
			rarity = UNCOMMON
			difficulty = NORMAL
		rosewood_petals
			icon_state="petals"
			statusprops = list("Healing" = 5)
			physicalprops = list("Scent" = list("rosey fragrance",SUBSTANTIAL))
			pri_clr = "white"
			sec_clr = "light rose"
			difficulty = EASY
			rarity = COMMON
		rosewood_leaves
			icon_state="leaves"
			statusprops = list()
			physicalprops = list("Scent" = list("rosey fragrance",WEAK))
			pri_clr = "light rose"
		crimson_down_petals
			icon_state="petals"
			statusprops = list("Enfeebled" = 5,"Agitated" = 5,"Stimulated" = 10)
			physicalprops = list("Scent" = list("spicy odor",WEAK),"Taste" = list("spicy taste",SUBSTANTIAL))
			pri_clr = "crimson"
			sec_clr = "dark crimson"
			difficulty = EASY
			rarity = COMMON
		waterlace_pad
			icon_state = "pad"
			pri_clr = "green"
			statusprops = list("Disoriented" = 5,"Sobering" = 5)
			physicalprops = list("Taste" = list("bitter taste",SUBSTANTIAL))
		waterlace_petals
			icon_state = "petals"
			pri_clr = "white"
			sec_clr = "white"
			statusprops = list("Disoriented" = 10,"Soothed" = 10,"Sobering" = 5)
			physicalprops = list("Scent" = list("fresh scent",WEAK),"Taste" = list("bitter taste",FAINT))
			difficulty = EASY
			rarity = COMMON
		waterlace_root
			icon_state = "rootsm"
			pri_clr = "green"
			statusprops = list("Disoriented" = 7,"Sobering" = 7)
			physicalprops = list("Taste" = list("bitter taste",FAINT))
			difficulty = EASY
			rarity = COMMON
		messicar_leaves
			icon_state = "leaves"
			pri_clr = "green"
			statusprops = list("Healing" = 10,"Soothed" = 5,"Confused" = 10)
			physicalprops = list("Taste" = list("sour taste",FAINT))
			difficulty = EASY
		messicar_root
			icon_state = "root"
			pri_clr = "brown"
			statusprops = list("Healing" = 15,"Soothed" = 5,"Confused" = 15)
			physicalprops = list("Taste" = list("woody taste",FAINT))
			difficulty = COMMON
		palimone_leaves
			icon_state = "leaves"
			pri_clr = "turquoise"
			statusprops = list("Refreshed" = 10,"Enfeebled" = 10)
			physicalprops = list("Scent" = list("refreshing scent",SUBSTANTIAL),"Taste" = list("bitter taste",FAINT),)
		palimone_sap
			icon_state="sap"
			statusprops = list("Refreshed" = 20,"Enfeebled" = 15)
			//statusprops = list("Status:Stamina" = -10, "Status:Mood" = -10,"Status:Intoxication"=-10)
			physicalprops = list("Scent" = list("refreshing scent",MILD),"Taste" = list("bittersweet taste",SUBSTANTIAL))
			pri_clr = "light muted sepia"
			rarity = COMMON
			difficulty = NORMAL
	bug
		icon='bugs.dmi'
		icon_state = "bugs"
		rarity = UNCOMMON
		mason_beetle
			pri_clr = "dark umber"
			statusprops = list("Healing" = 5,"Drained" = 5)
			physicalprops = list("Taste" = list("earthy taste",FAINT))
			difficulty = EASY
		rosewood_farmer
			pri_clr = "light muted red"
			statusprops = list("Regenerating" = 10, "Numbed" = 5,"Stimulated" = 5,"Agitated" = 10)
			physicalprops = list("Taste" = list("nutty taste",FAINT))
			difficulty = DIFFICULT
			rarity = RARE
		rosewood_aphid
			pri_clr = "light lime"
			statusprops = list("Stimulated" = 10,"Soothed" = 5,"Enfeebled" = 10)
			physicalprops = list()
			difficulty = NORMAL
			rarity = COMMON
		drake_mantis
			pri_clr = "dark green"
			statusprops = list("Numbed" = 15,"Soothed" = 5,"Confused" = 10)
			physicalprops = list("Taste" = list("nutty taste",FAINT))
			difficulty = NORMAL
			rarity = RARE
		examp1
			pri_clr = "green"
			statusprops = list("Healing" = 10,"Soothed" = 5,"Confused" = 10)
			physicalprops = list("Taste" = list("gooey taste",FAINT))
			difficulty = EASY
		examp2
			pri_clr = "green"
			statusprops = list("Healing" = 10,"Soothed" = 5,"Confused" = 10)
			physicalprops = list("Taste" = list("meaty taste",FAINT))
			difficulty = EASY
		examp3
			pri_clr = "green"
			statusprops = list("Healing" = 10,"Soothed" = 5,"Confused" = 10)
			physicalprops = list("Taste" = list("nutty taste",FAINT))
			difficulty = EASY

/*Blurring of sight and possibly enfeebling.  (-aware, -str, -const)


Nearly forgot the other 4:: Shinder : -stam, -mood
Larek Dolevic OOCs: +Neuro Mithridatism.

Messicar..hmm.  +health, +mood, -dex, -0int, -aware, -create"
Larek Dolevic says, "))"
Larek Dolevic says, "(( sweet with notes of sour"

Rosewood : no effect, sweet odor and taste; Shinder : -str, -const, - aware, biting odor, dusty taste;  Palimore : +const, +0int, +aware, +0create, +0person, minty odor and taste


Eller Grass

Larek Dolevic OOCs: Bittersweet, Fragrant, no effects
*/

	/*
	Regenerating
	Healing
	Refreshed // short term stamina boost
	Sobering
	Stimulated // inc awa, dex, cre
	Poisoned // ?
	Drained // stamina penalty
	Enfeebled // health penalty (Afflicted?)
	Numbed // pain resistance
	Confused // lower intelligence
	Soothed // increase serenity
	Agitated // increase rage
	Disoriented // reduce balance
	Strengthened // strength
	Reinforced?  Hardy? Hardened? // constitution
	Piqued?  Heightened? // alertness
	Limbered? Loosened? // dexterity
	Brightened? Wisened? // intelligence
	Fragrant?  // personality
	Hallucinating // ups creativity, causes imaginary events
	High // creativity and constitution, intelligence down


	*/

