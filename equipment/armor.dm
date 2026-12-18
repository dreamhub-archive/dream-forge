E
	var/wt="Unarmored"
	cuirass
		wornon=list("chestarmor")
		gender="neuter"
		genderstate=1
		sec_clr="gold"
		wt="LightArm"
		speed=2
		mantle
			Jyen
				desc="This Ajyendari lamellar mantle is a simple armor, offering rather limited \
					protection to the upper torso but providing excellent mobility.  It is \
					commonly worn by Ajyendari militia and bandits."
				icon='JyenMantle.dmi'
				icon_state="mantle"
				worth=25
				speed=1
				strength=1.6
				Steel
					name="Ajyendari steel lamellar mantle"
					material="steel"
				Iron
					name="Ajyendari iron lamellar mantle"
				Leath
					name="Ajyendari leather lamellar mantle"
					material="leather"
					dyeable=7
					pri_clr="brown"
					sec_clr="none"
		leath
			name="leather cuirass"
			icon='leatherc.dmi'
			icon_state="leather"
			pri_clr="brown"
			sec_clr="none"
			material="leather"
			dyeable=7
			worth=30
			desc="This light, nondescript leather armor provides fair protection against lighter weaponry--slashes in \
				  particular."
			Leath{name="leather cuirass"}

			RelLeath
				name="Relforsian leather cuirass"
				icon='relleathc.dmi'
				sec_clr="dark gray"
				ter_clr="silver"
				worth=50
				abilitymods=list("Res_Piercing"=2,"Res_Slashing"=2) // [[Check these
				desc="This leather armor is of a Relforsian make, and is tailored to better withstand piercing and slashing \
					  attacks."
			DarLeath
				name="Darodinese hide cuirass"
				icon='darhidec.dmi'
				material="leather"
				sec_clr="khaki"
				icon_state="hide"
				worth = 40
				abilitymods=list("Res_Cleaving"=2,"Res_Bladed"=2)
				desc="This Darodinese hide armor is light, but bulky.  It is designed to better protect against \
				cleaving and bladed weapons."
		scale
			icon='scalemailc.dmi'
			icon_state="scalemail"
			wt="MedArm"
			worth = 40
			desc="This nondescript scale armor provides good protection against light and medium weapons--especially blunt \
				  attacks."
			strength=1
			abilitymods=list("Res_Blunt"=2)
			Iron{name="iron scale armor";material="iron";sec_clr="silver"}
			Steel{name="steel scale armor";material="steel"}
			Silver{name="silver scale armor";material="silver"}
			OreScale
				name="Orecrestian scale armor"
				icon='orecrestscalec.dmi'
				material="steel"
				sec_clr="silver"
				worth = 65
				abilitymods=list("Res_Blunt"=3,"Res_Thrust"=3)
				desc="This heavier Orecrestian scale armor is designed with heavier blunt attacks in mind, but features thicker \
					  square scales with more overlap in order to improve protection against thrusts as well."
			DarScale
				name="Darodinese scale armor"
				icon='darscalec.dmi'
				material="steel"
				sec_clr="khaki"
				worth = 50
				dyeable = 2
				abilitymods=list("Res_Blunt"=2,"Res_Cleaving"=2,"Res_Bladed"=2)
				desc="This bulky Darodinese scale armor is designed to withstand heavy slashing and cleaving attacks."
		chain
			icon='chainmailc.dmi'
			icon_state="chainmail"
			wt="MedArm"
			worth = 50
			strength=1.5
			abilitymods=list("Res_Blunt"=-2)
			desc="This typical chainmail hauberk offers good protection against a variety of light and medium weapons--\
				  but it is especially vulnerable to blunt strikes."
			Iron{name="iron chainmail";material="iron";sec_clr="silver"}
			Steel{name="steel chainmail";material="steel"}
			Silver{name="silver chainmail";material="silver"}
		plate
			icon='platemailc.dmi'
			icon_state="platemail"
			wt="HeavyArm"
			worth = 75
			strength=2
			Iron{name="iron platemail";material="iron";sec_clr="silver"}
			Steel{name="steel platemail";material="steel"}
			Silver{name="silver platemail";material="silver"}
			desc="This heavy, plain plate armor offers excellent protection against slashing attacks and is still \
				  effective against blunt and piercing attacks."
			RelPlate
				name="Relforsian platemail"
				icon='relcuirass.dmi'
				sec_clr="gold"
				material="steel"
				wt="MedArm"
				wornon=list("chestarmor","rshoulder","lshoulder")
				worth = 110
				strength=1.5
				abilitymods=list("Res_Piercing"=1,"Res_Slashing"=1)
				desc="Relforsian platemail is lighter than most platemail, with thinner, and mobility-friendly plates.  \
					  The armor is designed to provide more adequate protection against slashing and piercing attacks, but is more \
					  vulnerable to cleaving and blunt attacks.  The pauldrons are built onto this armor directly."
			SFPlate
				name="Steel Fist platemail"
				icon='steelfistc.dmi'
				sec_clr="light yellow"
				material="steel"
				worth = 200
				strength=3
				desc="This Steel Fist platemail is among the heaviest suits of armor ever mass-produced. \
					  It renders its wearer nearly invulnerable to all manner of physical attacks."
			GFPlate
				name="Gold Fist platemail"
				icon='steelfistc.dmi'
				sec_clr="light yellow"
				material="gold"
				worth = 300
				strength=3.5
				desc="This Gold Fist platemail is among the heaviest suits of armor ever mass-produced. \
					  It renders its wearer nearly invulnerable to all manner of physical attacks."
			OrePlate
				name="Orecrestian platemail"
				icon='orecrestc.dmi'
				sec_clr="silver"
				material="steel"
				worth = 150
				abilitymods=list("Res_Crushing"=-2,"Res_Slashing"=2)
				desc="Orecrestian platemail is heavy armor designed to better withstand slashing attacks, \
					  but it does so at the expense of protection against direct crushing damage."
			/*TsirPlate
				name="Tsir fresorium platemail"
				icon='tsirfresc.dmi'
				material="fresorium"
				wornon=list("chestarmor","rshoulder","lshoulder")*/
	greaves
		wornon=list("legarmor")
		wt="LightArm"
		speed=2
		leg_guards
			Jyen
				icon='jyenlegguards.dmi'
				icon_state="guards"
				desc="These leg guards primarily protect the upper thighs, and seem almost \
					more decorative than functional.  They are commonly worn by Ajyendari \
					duelists and light militia."
				worth=40
				Leath
					name="Ajyendari leather leg guards"
					material="leather"
					pri_clr="red"
					sec_clr="silver"
					dyeable=7
					desc="These leg guards primarily protect the upper thighs, and seem almost \
						more decorative than functional.  They are commonly worn by Ajyendari \
						duelists and light militia."

		leath
			material="leather"
			icon='leatherg.dmi'
			icon_state="leather"
			dyeable=7
			worth=30
			desc="These light, nondescript leather greaves provide fair protection against lighter weaponry--slashes in \
				  particular."
			Leath{name="leather leggings";dyeable=7}
		scale
			icon='scalemailg.dmi'
			icon_state="scalemail"
			wt="MedArm"
			worth = 40
			strength=1
			abilitymods=list("Res_Blunt"=2)
			desc="These nondescript scale greaves provide good protection against light and medium weapons--especially blunt \
				  attacks."
			Iron{name="iron scale greaves";material="iron"}
			Steel{name="steel scale greaves";material="steel"}
			Silver{name="silver scale greaves";material="silver"}
		chain
			icon='chainmailg.dmi'
			icon_state="chainmail"
			wt="MedArm"
			worth = 50
			strength=1.5
			abilitymods=list("Res_Blunt"=-2)
			desc="These average chainmail greaves offer great protection against a variety of light and medium weapons--\
				  but they are especially vulnerable to blunt strikes."
			Iron{name="iron chain leggings";material="iron"}
			Steel{name="steel chain leggings";material="steel"}
			Silver{name="silver chain leggings";material="silver"}
		plate
			icon='platemailg.dmi'
			icon_state="platemail"
			wt="HeavyArm"
			worth = 75
			strength=2
			Iron{name="iron plate greaves";material="iron"}
			Steel{name="steel plate greaves";material="steel"}
			Silver{name="silver plate greaves";material="silver"}
			desc="These heavy, plain plate greaves offer excellent protection against slashing attacks and are still \
				  effective against blunt and piercing attacks."
			SFPlate
				name="Steel Fist greaves"
				icon='steelfistg.dmi'
				icon_state="platemail"
				material="steel"
				worth = 200
				strength=3
				desc="These Steel Fist greaves are among the heaviest armor ever mass-produced. \
					  It renders its wearer nearly invulnerable to all manner of physical attacks."
			GFPlate
				name="Gold Fist greaves"
				icon='steelfistg.dmi'
				icon_state="platemail"
				material="gold"
				worth = 300
				strength=3.5
				desc="These Gold Fist greaves are among the heaviest armor ever mass-produced. \
					  It renders its wearer nearly invulnerable to all manner of physical attacks."
	pauldrons
		verb/Accessorize()
			set src in usr.contents
			set category=null
			if(usr.GetStatusEffect("Knocked Out")) return 0
			var/equipit=equipped
			Unequip(usr)
			if(icon_state==initial(icon_state))
				icon_state="[initial(icon_state)]l"
				wornon=list("lshoulder")
			else if(icon_state=="[initial(icon_state)]l")
				icon_state="[initial(icon_state)]r"
				wornon=list("rshoulder")
			else if(icon_state=="[initial(icon_state)]r")
				icon_state=initial(icon_state)
				wornon=list("lshoulder","rshoulder")
			if(equipit){Equip(usr)}

		wornon=list("lshoulder","rshoulder")
		icon='pauldrons.dmi'
		icon_state="pauldron"
		wt="MedArm"
		worth = 40
		strength=1
		desc="These plain pauldrons offer excellent protection for ones shoulder, effective against the \
			  full spectrum of melee attacks.  Right-click to accessorize."
		Iron{name="iron pauldrons";material="iron"}
		Steel{name="steel pauldrons";material="steel"}
		Silver{name="silver pauldrons";material="silver"}
		SFPaul
			name="Steel Fist pauldrons"
			icon='fistpauldrons.dmi'
			wt="HeavyArm"
			material="steel"
			sec_clr="gold"
			worth = 75
			strength=2
			desc="These heavy Steel Fist pauldrons offer incredible protection for ones shoulders, effective against the \
				  full spectrum of melee attacks.  Right-click to accessorize."
		GFPaul
			name="Gold Fist pauldrons"
			icon='fistpauldrons.dmi'
			wt="HeavyArm"
			material="gold"
			sec_clr="gray"
			worth = 100
			strength = 2.5
			desc="These heavy Gold Fist pauldrons offer unparalleled protection for ones shoulders, effective against the \
				  full spectrum of melee attacks.  Right-click to accessorize."
		OCPaul
			name = "Orecrestian pauldrons"
			icon = 'OCpauldrons.dmi'
			material = "steel"
			worth = 60
			strength = 1.25
			desc = "These pauldrons feature a distinctly Orecrestian form factor.  Right-click to accessorize."
		OceronPaul
			name = "Oceronian pauldrons"
			icon = 'OCpauldronsheavy.dmi'
			material = "steel"
			wt="HeavyArm"
			pri_clr = "silver"
			sec_clr = "black"
			dyeable = 6
			strength = 1.5
			worth = 80
			wt="HeavyArm"
			desc = "These massive Orecrestian pauldrons are issued to Oceronian soldiers, and favored by practitioners of \
					Javric.  They are frequently worn solely on a shield-bearing arm, in complement to a traditional \
					Orecrestian pauldron.  Right-click accessorize."

	handwear
		verb/Accessorize()
			set src in usr.contents
			set category=null
			if(usr.GetStatusEffect("Knocked Out")) return 0
			var/equipit=equipped
			Unequip(usr)
			if(icon_state==initial(icon_state))
				icon_state="[initial(icon_state)]l"
				wornon=list("lglove")
			else if(icon_state=="[initial(icon_state)]l")
				icon_state="[initial(icon_state)]r"
				wornon=list("rglove")
			else if(icon_state=="[initial(icon_state)]r")
				icon_state=initial(icon_state)
				wornon=list("lglove","rglove")
			if(equipit){Equip(usr)}

		wornon=list("lglove","rglove")

		gloves
			icon='gloves.dmi'
			icon_state="glove"
			wt="LightArm"
			worth = 10
			abilitymods=list("Unarmed"=1)
			dyeable=7
			desc="These light gloves offer more in the way of fashion than in hand protection.  Right-click to accessorize."

		gauntlets
			icon='gauntlets.dmi'
			icon_state="gauntlet"
			wt="MedArm"
			worth = 40
			strength=1
			abilitymods=list("Unarmed"=3)
			desc="These plain gauntlets offer decent protection for ones hands; they are most effective against \
				  slashing attacks.  Right-click to accessorize."
			Iron{name="iron gauntlets";material="iron"}
			Steel{name="steel gauntlets";material="steel"}
			Silver{name="silver gauntlets";material="silver"}
			SFgauntlets
				name="Steel Fist gauntlets"
				icon='SFgauntlets.dmi'
				wt="HeavyArm"
				material="steel"
				sec_clr="gold"
				worth = 75
				strength=1.5
				desc="These heavy Steel Fist gauntlets offer incredible protection for ones hands, effective against the \
					  full spectrum of melee attacks.  Right-click to accessorize."
			GFgauntlets
				name="Gold Fist gauntlets"
				icon='SFgauntlets.dmi'
				wt="HeavyArm"
				material="gold"
				sec_clr="gray"
				worth = 100
				strength=1.5
				desc="These heavy Gold Fist gauntlets offer unparalleled protection for ones hands, effective against the \
					  full spectrum of melee attacks.  Right-click to accessorize."


	headgear
		wornon=list("headgear")
		icon_state="helmet"
		norace=list("Toraka","Soraka","Coraka","Corada'an","Blood Spawn")
		speed=1
		helmet
			icon='helmet.dmi'
			icon_state="helmet"
			wt="MedArm"
			worth = 50
			strength=1
			desc="This generic helmet offers decent protection for ones head; it is more vulnerable to \
				  piercing and blunt attacks."
			Iron{name="iron helmet";material="iron"}
			Steel{name="steel helmet";material="steel"}
			Silver{name="silver helmet";material="silver"}
			OreHelm
				name="Orecrestian helm"
				icon='orecresthelmet.dmi'
				icon_state="helmet"
				sec_clr="light yellow"
				material="steel"
				worth = 65
				strength=1
				abilitymods=list("Res_Piercing"=2)
				desc="This Orecrestian helm offers better protection against piercing attacks than \
					  more open helmets."
			OceronHelm
				name="Oceronian helm"
				icon='oceronianhelm.dmi'
				icon_state="helmet"
				pri_clr = "dark gray"
				sec_clr="light gray"
				material="steel"
				worth = 90
				strength=1.2
				//abilitymods=list("Res_Piercing"=2)
				desc="This officer's helm bears the marks of House Oceron among traditional Orecrestian \
					engraving.  It is of finer quality than most Orecrestian helmets."
			SFHelm
				name="Steel Fist helm"
				icon='fisthelmet.dmi'
				icon_state="closed helmet"
				wt="HeavyArm"
				sec_clr="light yellow"
				material="steel"
				worth = 90
				strength=1.5
				desc="This heavy Steel Fist helm offers excellent protection against a variety of melee attacks."
			GFHelm
				name="Gold Fist helm"
				icon='fisthelmet.dmi'
				icon_state="closed helmet"
				wt="HeavyArm"
				sec_clr="light yellow"
				material="gold"
				worth = 125
				strength=1.5
				desc="This heavy Gold Fist helm offers excellent protection against a variety of melee attacks."
	footwear
		icon='boots.dmi'
		wornon=list("footwear")
		icon_state="metal boots"
		speed=1
		boots
			wt="LightArm"
			worth = 50
			desc="These plain metal boots offer good protection in combat, but not much else."
			Leath
				name="leather boots";material="leather";icon_state="boots";dyeable=7
				desc="Leather boots: universal footwear for the common man."
				pri_clr="brown"
				worth = 30
				desc="These plain, light leather boots are universal footwear for the common man, offering the \
					  minimum in foot protection."
			Iron{name="iron boots";material="iron";wt="MedArm"}
			Steel{name="steel boots";material="steel";wt="MedArm"}
			Silver{name="silver boots";material="silver";wt="MedArm"}
			SFBoots
				name="Steel Fist boots"
				icon='steelfistb.dmi'
				icon_state="boots"
				wt="HeavyArm"
				sec_clr="light yellow"
				material="steel"
				worth = 80
				strength=1
				desc="These heavy Steel Fist boots offer excellent protection in combat at the cost of some \
					  mobility and comfort."
			GFBoots
				name="Gold Fist boots"
				icon='steelfistb.dmi'
				icon_state="boots"
				wt="HeavyArm"
				sec_clr="light yellow"
				material="gold"
				worth = 120
				strength=1
				desc="These heavy Gold Fist boots offer excellent protection in combat at the cost of some \
					  mobility and comfort."

	shield
		wornon=list("shield","ritem")
		wt="LightArm"
		worth = 50
		var/blockpercent=10
		/*tower_shield
			icon='towershield.dmi';icon_state="kite shield"
			desc="This heavy, nondescript tower shield provides excellent protection from \
				  all manner of attacks."
			worth = 100
			Iron{name="iron tower shield";material="iron"}
			Steel{name="steel tower shield";material="steel"}
			Silver{name="silver tower shield";material="silver"}
		kite_shield
			icon='kiteshield.dmi';icon_state="kite shield"
			desc="This large, nondescript kite shield provides great protection from \
				  all manner of attacks."
			worth = 85
			Iron{name="iron kit shield";material="iron"}
			Steel{name="steel kit shield";material="steel"}
			Silver{name="silver kit shield";material="silver"}
		round_shield
			icon='roundshield.dmi';icon_state="round shield"
			desc="This nondescript round shield provides decent protection from \
				  all manner of attacks."
			worth = 65
			Iron{name="iron round shield";material="iron"}
			Steel{name="steel round shield";material="steel"}
			Silver{name="silver round shield";material="silver"}*/
		buckler
			icon='buckler.dmi';icon_state="buckler"
			desc="This small, nondescript buckler provides light and minimal protection from \
				  all manner of attacks."
			worth = 50
			Iron{name="iron buckler";material="iron"}
			Steel{name="steel buckler";material="steel"}
			Silver{name="silver buckler";material="silver"}
		Oreshield
			name="Orecrestian shield"
			icon='oreshield.dmi';icon_state="shield"
			desc="This large rectangular shield is clearly of Orecrestian make.  The steel base is \
				relatively thin, but a hardened leather strip down the middle increases the shield's sturdiness without \
				adding substantial weight."
			worth = 100
			dyeable = 6
			sec_clr="blue"
			ter_clr="silver"
			material="steel"
			wt="MedArm"
		/*SFTower
			name="Steel Fist Tower Shield"
			icon='SFshield.dmi';icon_state="tower"
			wt="HeavyArm"
			sec_clr="light yellow"
			material="steel"
			worth = 175
			desc="This super-heavy Steel Fist tower shield provides incredible protection from \
				  all manner of attacks."
		GFTower
			name="Gold Fist Tower Shield"
			icon='SFshield.dmi';icon_state="tower"
			wt="HeavyArm"
			sec_clr="light yellow"
			material="gold"
			worth = 300
			desc="This super-heavy Gold Fist tower shield provides incredible protection from \
				  all manner of attacks."
		SFArm
			name="Steel Fist Arm Shield"
			icon='SFshield.dmi';icon_state="arm"
			wt="HeavyArm"
			sec_clr="light yellow"
			material="steel"
			worth = 140
			desc="This heavy Steel Fist hinged arm shield provides excellent protection from \
				  all manner of attacks.  It can also be used effectively as a secondary weapon."
		GFArm
			name="Gold Fist Arm Shield"
			icon='SFshield.dmi';icon_state="arm"
			wt="HeavyArm"
			sec_clr="light yellow"
			material="gold"
			worth = 250
			desc="This heavy Steel Fist hinged arm shield provides excellent protection from \
				  all manner of attacks.  It can also be used effectively as a secondary weapon."*/


