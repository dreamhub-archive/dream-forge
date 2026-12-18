var/list/races=list("Human"=list("Orecrestian","Pontran","Relforsian","Steel Fisted","Torrential","Ahnsworn","Aturach","Ajyendari","Ceslian","Darodinese","Dorolhan","Genbuktani","Kandonian","Lohrian","Maskeian","Moerese"),\
"Sharnean"=list("Kin","Volethic"),"Tsïr"=list("Tsïradhel","Laserak","Sartoxian"),\
"Maraq"=list("Uni","Oishi","Nuin"),"Aka"=list("Toraka","Soraka","Coraka"))
#define TONES1 "dark brown","dark muted rust","dark umber","dark amber"
#define TONES2 "dark muted amber","dark sienna","dark muted salamander","dark muted orange"
#define TONES3 "brown","khaki","muted sepia","muted salamander"
#define TONES4 "muted amber","sienna","muted orange","light amber"
#define TONES5 "light muted orange","light muted salamander","light sienna","light brown"
def
	parent_type=/area
	race
		var/list/hairstyles[]=list("messy1","messy2","messy3","spiky1","spiky2","spiky3",\
			"tradesman1","tradesman2","tradesman3","bald0")
		var/list/femhairstyles[]=list("lbang1","lbang2","lbang3","rbang1","rbang2","rbang3","straight1","straight2","straight3",\
			"ponytail1","ponytail2","ponytail3","rellayers1","rellayers2","rellayers3")
		var/list/haircolors[]=list("black","brown","muted brown","dark brown","light brown","umber","muted umber","sepia","sienna","dark khaki","gold","red","dark yellow","yellow","gray","light gray","dark gray","white")
		var/list/skills[]=list()
		var/list/eyecolors[]=list("brown","muted brown","dark brown","light brown","umber","muted umber","sepia","sienna","dark khaki","dark blue","blue","light blue","dark green","gray")
		var/list/skintones[]=list(TONES2,TONES3,TONES4)
		var/list/defaulttone="light muted orange"
		var/history="This history entry must still be written." // We could just use desc for this...
		var/list/attribute[]=list("strength"=40,"intelligence"=40,"constitution"=40,"awareness"=40,"creativity"=40,"dexterity"=40,"personality"=40,"luck"=40)
		var/technique="Common"
		var/parentrace="Human"
		var/overridegender
		var/list/languages[]=list()
		icon='human.dmi'
		New(){..();if(name){tag=name}else{tag="[src]"}}
		//Humans
		Human
			name="Human"
			history="Centuries ago, humankind landed in this \
			\"Lost Realm\"--they themselves the remnants of a now \
			forgotten continent.  Yet even so long after the Arrival, \
			this new world is still known by that name, while the \
			origin of humanity has itself been lost.  Over the \
			centuries, humans have established many kingdoms and \
			empires, of which 17 remain today."
			languages=list("Common")
		Orecrestian
			name="Orecrestian"
			history="(or'CRES'ti'an)\nThe people of Orecrest enjoy \
			a safe, comfortable life in one of the Realm's \
			wealthiest nations.  The people of Orecrest excel in \
			trades of all kinds, but are particularly adept at metal crafts."
			attribute=list("strength"=40,"intelligence"=45,"constitution"=35,"awareness"=30,"creativity"=45,"dexterity"=40,"personality"=45,"luck"=40)
			languages=list("Common")
			defaulttone="light sienna"
			skintones=list(TONES3,TONES4,TONES5)
		Ahnsworn
			name="Ahnsworn"
			history="(AWN'sworn)"
			attribute=list("strength"=40,"intelligence"=45,"constitution"=30,"awareness"=45,"creativity"=35,"dexterity"=35,"personality"=50,"luck"=40)
			languages=list("Common")
			defaulttone="light sienna"
			skintones=list(TONES3,TONES4,TONES5)
		Ajyendari
			name="Ajyendari"
			//icon='humanm.dmi'
			attribute=list("strength"=40,"intelligence"=40,"constitution"=45,"awareness"=35,"creativity"=40,"dexterity"=45,"personality"=40,"luck"=35)
			history="(azh'in'DAR'ee)\nThe nation of Ajyendar is \
			built upon tradition and honor.  Once one of the Lost Realm's \
			largest nations, the Generational War sparked a long and \
			bloody civil war ending in the creation of two new \
			nations:  Kandonia and Lohrkand."
			technique="Jyen"
			languages=list("Common")
			defaulttone="brown"
			skintones=list(TONES1,TONES2,TONES3)
		Kandonian
			name="Kandonian"
			attribute=list("strength"=40,"intelligence"=45,"constitution"=40,"awareness"=40,"creativity"=40,"dexterity"=40,"personality"=40,"luck"=35)
			hairstyles=list("messy1","messy2","messy3","spiky1","spiky2","spiky3",\
				"tradesman2","tradesman2","tradesman3","ponbraids1","ponbraids2","ponbraids3","bald0")
			history="(kan'DOH'nee'en)\nKandonia, \
			\"The Land of Kand\", was wrested from Ajyendar's \
			grasp by a little-known cult, anonymously funded by  \
			Delsorath, at the beginning of the Generational \
			War.  This cult worshipped Kand, god of the sun, \
			but has since blossomed into the Enlightened, the \
			temple that now commands Kandonia's theocratic \
			government."
			//icon='humand.dmi'
			languages=list("Common")
			skintones=list(TONES1,TONES2,TONES3)
			defaulttone="dark umber"
		Lohrian
			name="Lohrian"
			attribute=list("strength"=35,"intelligence"=40,"constitution"=30,"awareness"=40,"creativity"=40,"dexterity"=50,"personality"=40,"luck"=45)
			history="(LORE'ee'in)\nShortly after spliting with \
			Ajyendar, Kandonia itself was divided, it's heavily wooded \
			western half becoming Lohrkand.  Lohrkand is rough Tsïr for \
			\"Without Kand\" and the people of Lohrkand love \
			the shade and peace of their forested nation.  \
			Since its division, Lohrkand has been cloaked in \
			a mysterious--but tranquil--eternal night."
			technique="Jyen"
			languages=list("Common")
			defaulttone="light brown"
			skintones=list(TONES3,TONES4,TONES5)
		Maskeian
			name="Maskeian"
			attribute=list("strength"=35,"intelligence"=45,"constitution"=30,"awareness"=50,"creativity"=30,"dexterity"=45,"personality"=40,"luck"=45)
			eyecolors=list("dark blue","blue","light blue","dark green","green","gray","dark gray","red")
			haircolors=list("black","brown","dark brown","light brown","red","light red","yellow","dark gray","light gray")
			history="(mass'KEE'an)\n"
			technique="Common"
			languages=list("Common")
			defaulttone="light sienna"
			skintones=list(TONES3,TONES4,TONES5)
		Steel_Fisted
			name="Steel Fisted"
			attribute=list("strength"=50,"intelligence"=40,"constitution"=45,"awareness"=35,"creativity"=35,"dexterity"=45,"personality"=35,"luck"=35)
			history="Steel Fist is another \
			creation of the Generational War, broken off of \
			Ceslin by Brend \"Gauntlet\" Kastevlar, the former Duke of Southern Dusk. \
			Steel Fist has a very militant society; its army \
			is considered to be the best trained in the Lost \
			Realm.  Gauntlet has recently been exiled and no longer \
			directly controls the country."
			technique="Steel Fist"
			languages=list("Common")
			defaulttone="light amber"
		Torrential
			name="Torrential"
			attribute=list("strength"=30,"intelligence"=45,"constitution"=35,"awareness"=40,"creativity"=45,"dexterity"=40,"personality"=50,"luck"=35)
			history="(tor'en'chul)\n"
			technique="Common"
			languages=list("Common")
			defaulttone="light salamander"
			skintones=list(TONES3,TONES4,TONES5)
		Moerese
			name="Moerese"
			attribute=list("strength"=30,"intelligence"=40,"constitution"=35,"awareness"=40,"creativity"=40,"dexterity"=45,"personality"=35,"luck"=55)
			history="(mo'AIR'ese)\n"
			technique="Common"
			languages=list("Common")
			defaulttone="muted amber"
		Relforsian
			name="Relforsian"
			attribute=list("strength"=35,"intelligence"=45,"constitution"=40,"awareness"=35,"creativity"=40,"dexterity"=40,"personality"=45,"luck"=40)
			history="(rel'FOR'zhen)\n"
			technique="Common"
			languages=list("Common")
			defaulttone="sienna"
		Pontran
			name="Pontran"
			attribute=list("strength"=40,"intelligence"=35,"constitution"=40,"awareness"=30,"creativity"=40,"dexterity"=45,"personality"=40,"luck"=50)
			hairstyles=list("messy1","messy2","messy3","spiky1","spiky2","spiky3",\
				"tradesman2","tradesman2","tradesman3","ponbraids1","ponbraids2","ponbraids3","bald0")
			history="(pawn'tren)\n"
			technique="Common"
			//icon='humanm.dmi'
			languages=list("Common")
			defaulttone="khaki"
			skintones=list(TONES1,TONES2,TONES3)
		Ceslian
			name="Ceslian"
			attribute=list("strength"=45,"intelligence"=40,"constitution"=40,"awareness"=40,"creativity"=35,"dexterity"=50,"personality"=40,"luck"=30)
			history="(ces'lee'en)\n"
			//icon='humanm.dmi'
			technique="Common"
			languages=list("Common")
			defaulttone="light amber"
		Aturach
			name="Aturach"
			attribute=list("strength"=30,"intelligence"=50,"constitution"=35,"awareness"=45,"creativity"=45,"dexterity"=40,"personality"=35,"luck"=40)
			history="(ah'tur'ahch)\n"
			technique="Common"
			languages=list("Common")
			defaulttone="light sienna"
			skintones=list(TONES3,TONES4,TONES5)
		Genbuktani
			name="Genbuktani"
			attribute=list("strength"=40,"intelligence"=40,"constitution"=40,"awareness"=45,"creativity"=35,"dexterity"=50,"personality"=30,"luck"=40)
			history="(\[g]en'book'TAW'nee)"
			technique="Common"
			languages=list("Common")
			defaulttone="muted sepia"
		Darodinese
			name="Darodinese"
			attribute=list("strength"=50,"intelligence"=35,"constitution"=50,"awareness"=30,"creativity"=35,"dexterity"=40,"personality"=40,"luck"=40)
			history="(dare'o'di'nese)"
			technique="Common"
			languages=list("Common")
			defaulttone="light muted orange"
			skintones=list(TONES3,TONES4,TONES5)
		Dorolhan
			name="Dorolhan"
			attribute=list("strength"=45,"intelligence"=40,"constitution"=50,"awareness"=35,"creativity"=35,"dexterity"=40,"personality"=40,"luck"=35)
			history="(door'roll'han)"
			technique="Common"
			languages=list("Common")
			defaulttone="muted orange"


		//Maraq
		Maraq
			name="Maraq"
			icon='maraq.dmi'
			eyecolors=list("dark blue","blue","light blue","cyan","blue green","green","sea green","purple","light gray")
			haircolors=list("blue","light blue","cyan","blue green","green","sea green")
			history="(muh'ROCK)\nThe mysterious Maraqs are a very \
			proud people.  The long history of their secluded \
			underwater kingdom is steeped in mythology.  It is \
			said that some Maraqs disguise themselves as other \
			races and walk amongst us, amazing people with their \
			wonderful swimming technique."
			languages=list("Maraqi")
			parentrace="Maraq"
		Uni
			name="Uni"
			attribute=list("strength"=40,"intelligence"=40,"constitution"=40,"awareness"=45,"creativity"=40,"dexterity"=55,"personality"=30,"luck"=30)
			icon='maraq.dmi'
			eyecolors=list("dark blue","blue","red","yellow","light blue","cyan","blue green","green","sea green","purple","light gray")
			haircolors=list("brown","black","gray","green","sea green")
			history="(yoo'nee)\nGenerally considered to be the model Maraq, \
			the Uni possess excellent dexterity and skin as blue as the ocean."
			languages=list("Maraqi")
			skintones=list("turquoise","light blue","light muted blue","cyan","light muted cyan")
			defaulttone="cyan"
			parentrace="Maraq"
		Oishi
			name="Oishi"
			attribute=list("strength"=40,"intelligence"=45,"constitution"=40,"awareness"=40,"creativity"=40,"dexterity"=50,"personality"=35,"luck"=30)
			icon='maraq.dmi'
			eyecolors=list("black")
			haircolors=list("black")
			history="(oh'ish'ee)\nSaid to be a curse on the Maraq, \
			the Oishi are born red and are missing gills, so they cannot \
			breathe underwater. Many are banished to Seiion island. \
			They are born with red skin, black eyes, and black hair."
			languages=list("Maraqi")
			skintones=list("rose","crimson","red","scarlet","salamander","rust","light red")
			defaulttone="scarlet"
			parentrace="Maraq"
		Nuin
			name="Nuin"
			attribute=list("strength"=35,"intelligence"=45,"constitution"=35,"awareness"=45,"creativity"=45,"dexterity"=50,"personality"=35,"luck"=30)
			icon='maraq.dmi'
			eyecolors=list("dark blue","blue","light blue","cyan","blue green","green","sea green","purple","light gray","white")
			haircolors=list("blue","light blue","cyan","blue green","green","sea green","white")
			history="(NOO'en)\nThe Nuin are a less hardy strain of Maraq \
			than their Oni bretheren, but unlike the Oishi, the green-skinned \
			and keen Nuin have been thoroughly accepted into Maraqi society."
			languages=list("Maraqi")
			skintones=list("veridian","dark moss","dark green","dark lime","moss","green","lime","light moss","light green","light lime","light veridian")
			defaulttone="green"
			parentrace="Maraq"

		//Sharnean
		Sharnean
			name="Sharnean"
			hairstyles=list("sharnean1","sharnean2","sharnean3","bald0")
			history="(shar'NAY'en)\nAlthough they have been accepted \
			as a part of the human race, the Sharnean had inhabited \
			the Lost Realm indefinitely before the Arrival.  In mind and \
			body they are tall, light-skinned, black-haired humans.  \
			After the Arrival, their empire of Sharnea was reduced \
			to a small country in the desolate north of the Lost Realm."
			attribute=list("strength"=40,"intelligence"=45,"constitution"=40,"awareness"=45,"creativity"=40,"dexterity"=45,"personality"=35,"luck"=30)
			technique="Volethic"
			languages=list("Common","Sharnean")
			parentrace="Sharnean"
		Kin
			name="Kin"
			hairstyles=list("sharnean1","sharnean2","sharnean3","bald0")
			eyecolors=list("green","light green","dark green","gray")
			haircolors=list("black","dark gray","gray","light gray","white")
			history="The Kin make up the bulk of Sharnea's \
			upper-class.  Little is known--even among Sharneans--of \
			how the Kin came to be, or why they are considered the \
			superior of the race's divisions.  They are often recognizeable by \
			their bright green or cold gray eyes."
			attribute=list("strength"=40,"intelligence"=45,"constitution"=40,"awareness"=45,"creativity"=40,"dexterity"=45,"personality"=35,"luck"=30)
			technique="Volethic"
			languages=list("Common","Sharnean")
			parentrace="Sharnean"
			defaulttone="light sienna"
			skintones=list(TONES5)
		Volethic
			name="Volethic"
			hairstyles=list("sharnean1","sharnean2","sharnean3","bald0")
			eyecolors=list("blue","dark blue","light blue")
			haircolors=list("black","dark gray","gray","light gray","white")
			history="(vo'LAY'thick)\nThe Volethic are treated as the minority \
			of Sharnean society although they may surpass the Kin in population. \
			They are often discriminated against and forced into the lower class \
			although no one seems to know why.  In \
			appearance, they are no different from the Kin themselves \
			with the singular exception of their eye color--Volethic \
			have blue eyes."
			attribute=list("strength"=40,"intelligence"=45,"constitution"=40,"awareness"=45,"creativity"=45,"dexterity"=45,"personality"=35,"luck"=25)
			technique="Volethic"
			languages=list("Common","Sharnean")
			parentrace="Sharnean"
			defaulttone="light sienna"
			skintones=list(TONES5)
		//other
		Tsir
			name="Tsïr"
			history="(tseer)\nTsïr means \"people\" and the term \
			is generally applied to the Tsïradhel, but if legend \
			is to be believed, the darker skinned Laserak and Sartoxian \
			evolved from the \"True People\" some time ago."
			parentrace="Tsïr"
		Tsiradhel
			name="Tsïradhel"
			eyecolors=list("dark blue","blue","light blue","cyan","blue green","green","sea green","purple","light gray")
			haircolors=list("dark blue","blue","light blue","cyan","blue green","green","sea green","light gray")
			attribute=list("strength"=35,"intelligence"=45,"constitution"=30,"awareness"=45,"creativity"=40,"dexterity"=50,"personality"=35,"luck"=40)
			history="(tseer'ah'del)\nThe intelligent, white-skinned Tsïradhel \
			were the first people encountered after the Arrival.  \
			Correctly spelled Tsïr a'dhel, their name means \
			\"People of Truth\" or \"True People\".  They believe \
			they are the one true race of the Lost Realm; \
			all others came from elsewhere, like the humans."
			technique="Qsen"
			languages=list("Dhel")
			skintones=list("white","silver","light muted turquoise")
			defaulttone="white"
			parentrace="Tsïr"
		Sartoxian
			name="Sartoxian"
			eyecolors=list("red","orange","dark yellow","yellow","dark gray","dark red")
			attribute=list("strength"=50,"intelligence"=40,"constitution"=45,"awareness"=45,"creativity"=35,"dexterity"=40,"personality"=30,"luck"=35)
			history="(sar'TOX'ee'an OR sar'TOE'zhee'an)\nA mysterious race, \
			the Sartoxians were once Laserak, a small Laserak rebellion left \
			to establish there own colony. Their leader Sartox lead them into \
			the deepest parts of the Underrealm where they would hide from the \
			Laserak for hundreds of year, their skin eventually changing to a dark gray. \
			The Sartoxians are easily reconized by their dark skin and their bright eyes are\
			generally red or yellow."
			languages=list("Sartoxian")
			skintones=list("black","dark veridian","dark khaki","dark muted brown","dark gray")
			defaulttone="black"
			parentrace="Tsïr"
		Laserak
			name="Laserak"
			eyecolors=list("red","orange","dark yellow","dark purple","dark gray","dark red")
			attribute=list("strength"=35,"intelligence"=50,"constitution"=35,"awareness"=50,"creativity"=40,"dexterity"=45,"personality"=25,"luck"=40)
			history="(la ser ack)\n"
			technique="Qsen"
			languages=list("Laserak")
			skintones=list("midnight","dark blue","dark indigo","dark turquoise","dark midnight")
			defaulttone="midnight"
			parentrace="Tsïr"
		Aka
			name="Aka"
			history=""
			parentrace="Aka"
		Toraka
			name="Toraka"
			icon='aka.dmi'
			eyecolors=list("red","light red","orange","yellow","light blue")
			hairstyles=list("bald0")
			femhairstyles=list("bald0")
			history="(to'rah'kah')\n"
			overridegender="male"
			attribute=list("strength"=45,"intelligence"=35,"constitution"=40,"awareness"=55,"creativity"=30,"dexterity"=50,"personality"=25,"luck"=40)
			skintones=list("dark muted red","black","dark gray","dark muted salamander")
			defaulttone="black"
			parentrace="Aka"
		Soraka
			name="Soraka"
			icon='aka.dmi'
			eyecolors=list("red","light blue","cyan","dark blue")
			hairstyles=list("bald0")
			femhairstyles=list("bald0")
			history="(so'rah'kah')\n"
			overridegender="male"
			attribute=list("strength"=55,"intelligence"=35,"constitution"=45,"awareness"=45,"creativity"=30,"dexterity"=40,"personality"=30,"luck"=40)
			skintones=list("silver","white","light muted turquoise")
			defaulttone="silver"
			parentrace="Aka"
		Coraka
			name="Coraka"
			icon='aka.dmi'
			eyecolors=list("red","light red","orange","yellow","light blue")
			hairstyles=list("bald0")
			femhairstyles=list("bald0")
			history="(co'rah'kah')\n"
			overridegender="male"
			attribute=list("strength"=50,"intelligence"=35,"constitution"=45,"awareness"=50,"creativity"=30,"dexterity"=45,"personality"=25,"luck"=40)
			skintones=list("light muted orange","light muted gold","muted orange","muted gold","muted salamander")
			defaulttone="light muted orange"
			parentrace="Aka"



		Blood_Spawn
			name="Blood Spawn"
			history="\"Blood Spawn\" is often used to collectively \
			describe the mysterious, and therefore dangerous, races \
			of the realm.  The name comes from the translation of \
			\"Corada'an,\" but is used much more broadly."
			parentrace="Blood Spawn"
		Coradaan
			name="Corada'an"
			icon='coradaan.dmi'
			hairstyles=list("bald0")
			femhairstyles=list("bald0")
			eyecolors=list("dark red","red","light red","orange","yellow","dark purple","blue","dark blue","light blue","cyan")
			history="(cor'ah'dah'ahn)\nThe massive Corada'an are among the most \
			feared beings of the Lost Realm for obvious reasons."
			parentrace="Blood Spawn"
		Morlathe
			name="Morlathe"
			hairstyles=list("bald0")
			femhairstyles=list("bald0")
			eyecolors=list("black")
			parentrace="Blood Spawn"
		Envork
			name="Envork"
			icon='envork.dmi'
			hairstyles=list("bald0")
			femhairstyles=list("bald0")
			eyecolors=list("yellow","orange","blue","light blue","cyan")
			history="(en'vork)\n"
			languages=list("Envorki")
			parentrace="Envork"
