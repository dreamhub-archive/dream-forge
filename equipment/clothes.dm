E/clothes
	worth=5
	var/tmp/icon_state2
	var/tmp/list/wornon2
	dyeable=7
	archivegraphic=0 // Don't archive clothing graphics any more.
	Click()
		usr.HelpDisplay(name,"[desc]  [wornon2?"Right-click to accessorize.":""]",)
	verb/Accessorize()
		set src in usr.contents
		set category=null
		if(usr.GetStatusEffect("Knocked Out")) return 0
		if(icon_state2)
			var/equipit=equipped
			if(icon_state==icon_state2)
				if(equipit){Unequip(usr)}
				icon_state=initial(icon_state)
				var/list/l[]=new /list()
				l=wornon.Copy()
				wornon=new /list()
				for(var/v in wornon2){wornon+=v}
				wornon2=l.Copy()
			else
				if(equipit){Unequip(usr)}
				icon_state=initial(icon_state2)
				var/list/l[]=new /list()
				l=wornon.Copy()
				wornon=new /list()
				for(var/v in wornon2){wornon+=v}
				wornon2=l.Copy()
			if(equipit){Equip(usr)}
	shirt
		genderstate=1//shirt looks different on different genders
		icon_state="shirt"
		icon='shirt.dmi'
		sec_clr="black"
		desc="A simple cloth shirt. A cost-effective way to cover yourself."
		OreBlouse
			name="Orecrestian blouse"
			icon='oreblouse.dmi'
			icon_state="blouse"
			gender="female"
			genderstate=0
			desc="This Orecrestian blouse could be considered a commoner's finery."
			worth = 25
		RelShirt
			name="Relforsian shirt"
			icon='relshirt.dmi'
			desc="Worn by commoners and nobles alike, the Relforsian Shirt is a mainstay of Relforsian fashion.  \
				  The crossing patterns are reminiscent of Relforsian architecture."
			worth = 20
		OreShirt
			name="Orecrestian shirt"
			icon='oreshirt.dmi'
			ter_clr="gold"
			icon_state2="shirt open"
			wornon2=list("shirt")
			desc="Even common Orecrestian shirts are of slightly finer fabric than those of most nations."
			worth = 20
		OreTunic
			name="Orecrestian tunic"
			icon='oretunic.dmi'
			ter_clr="gold"
			icon_state="tunic"
			icon_state2="tunic open"
			wornon2=list("shirt")
			desc="Orecrestian tunics are nice, but typical wear for that country."
			worth = 25
		JyenShirt
			name="Ajyendari shirt"
			icon='jyenshirt.dmi'
			desc="This Ajyendar shirt features wraps around the arms to keep out sand."
			worth = 15
	pants
		icon='pants.dmi'
		icon_state="pants"
		wornon=list("pants")//have to define the list of locations it takes up
		desc="Simple cloth pants, a favorite of new and old adventurers alike."
		OrePants
			name="Orecrestian pants"
			icon='orepants.dmi'
			sec_clr="black"
			desc="These pants are only slightly finer than most common pants."
			worth = 20
		RelPants
			name="Relforsian pants"
			icon='relpants.dmi'
			sec_clr="black"
			desc="As is typical in their clothing, these Relforsian pants feature diagonals \
				and diamonds."
			worth = 18
		JyenPants
			name="Ajyendari pants"
			icon='jyenpants.dmi'
			desc="These baggy Ajyendar pants come together tightly at the ankles to keep out \
				sand."
			worth = 15
	dress
		gender="female"
		wornon=list("pants","shirt")
		icon_state="dress"
		OreDress
			name="Orecrestian dress"
			icon='oredress.dmi'
			sec_clr="gold"
			worth = 60
			wornon2=list("pants","shirt")
			icon_state2="dressbackless"
			desc="This fine Orecrestian dress is actually rather plain; the back can be removed for a somewhat less conservative look."
	skirt
		gender="female"
		icon_state="skirt"
		wornon=list("pants")
		OreSkirt
			name="Orecrestian skirt"
			icon='oreskirt.dmi'
			sec_clr="gold"
			worth = 17
			desc="This Orecrestian skirt is made of genuinely decent material, considering its commonplace nature."
		RelSkirt
			name="Relforsian skirt"
			icon='relskirt.dmi'
			sec_clr="silver"
			worth = 17
			desc="This skirt is a staple of Relforsian feminine fashion, exhibiting the same \
				crossing patterns and diagonals typically founded in their clothing."
	vest
		genderstate=1//vests look different on different genders
		icon='vest.dmi'
		icon_state="vest"
		icon_state2="vest undone"
		sec_clr="black"
		wornon=list("vest")
		wornon2=list("vest")
		OreVest
			name="Orecrestian vest"
			icon='orevest.dmi'
			sec_clr="gold"
			worth = 20
			desc="These vests are popular among Orecrest's burgeoning working class of tradesmen."
		JyenTunic
			name="Jyen tunic"
			icon='jyentunic.dmi'
			pri_clr="black"
			sec_clr="red"
			genderstate=1
			icon_state="jyentunic"
			icon_state2="jyentunic open"
			wornon2=list("vest")
			worth = 25
			desc="This \"tunic\" is dominated by a thick belt and doubles as a large holster for a set of Jyen."
	coat
		wornon=list("vest","cloak")
		LohrJacket
			name="LohrJyen jacket"
			genderstate=1
			icon_state="jyencoat"
			icon_state2="jyencoat2"
			icon='Jyencoat.dmi'
			sec_clr="black"
			worth = 50
			wornon2=list("vest","cloak")
			desc="This long jacket is designed with LohrJyen in mind; as such, it has a stylish cutaway on \
				the off-hand side to allow easier access to ones LohrJyen."
		OreJacket
			name="Orecrestian jacket"
			icon='orejacket.dmi'
			wornon=list("vest")
			sec_clr="black"
			ter_clr="gold"
			genderstate=1
			icon_state="jacket"
			icon_state2="jacket open"
			wornon2=list("vest")
			worth = 40
			desc="This Orecrestian jacket is of a very fine material; it is considered stylish everyday wear \
				by the upper-class."
		RelJacket
			name="Relforsian jacket"
			icon='reljacket.dmi'
			wornon=list("vest")
			sec_clr="gold"
			ter_clr="silver"
			genderstate=1
			icon_state="jacket"
			worth = 35
			desc="This Relforsian jacket features the same patterns typical of their garments; it is \
				most popular with Relforsian officials and captains."
		PonCoat
			name="Pontran Coat"
			icon='PonCptCoat.dmi'
			wornon=list("cloak")
			wornon2=list("cloak")
			sec_clr="silver"
			ter_clr="gold"
			icon_state="coat"
			icon_state2="coat2"
			worth = 40
			desc="This Pontran coat is popular amongst non-Relforsian captains of the Realm."
	apron
		genderstate=1
		icon_state="apron"
		wornon=list("vest")
		icon='apron.dmi'
		worth = 12
		desc="Apron's are typical wear for many craftsmen and shopkeepers; they are designed to store small tools \
			or currency, while keeping ones proper clothes clean."
	cloak
		icon='cloak.dmi'
		icon_state="cloak hood"
		icon_state2="cloak"
		wornon=list("cloak","headgear")//hooded cloak takes up the cloak slot and the head slot
		wornon2=list("cloak")//unhooded cloak only takes up the cloak slot
		sec_clr="black"
		desc="A cloth cloak with a hood. It's popular with assassins for its ability to hide one's identity."
		SharCloak
			name="Sharnean overcloak"
			icon='sharneanovercloak.dmi'
			ter_clr="silver"
			genderstate=1
			icon_state="sharneanovercloak"
			wornon=list("cloak")
			wornon2=null;icon_state2=null
			worth = 45
			desc = "Sharnean overcloaks are traditional Sharnean garments with relatively form-fitting, but \
				flowing, curves and stylized back and shoulder contours.  They are commonly worn by nobles and Kin."
		SharCloakLt
			name="light Sharnean overcloak"
			icon='sharovercloaklt.dmi'
			ter_clr="silver"
			genderstate=1
			icon_state="sharneanovercloak"
			wornon=list("cloak")
			wornon2=null;icon_state2=null
			worth = 40
			desc = "Sharnean overcloaks are traditional Sharnean garments with relatively form-fitting, but \
				flowing, curves and stylized back and shoulder contours.  They are commonly worn by nobles and Kin."
		RelCloak
			name="Relforsian cloak"
			icon='relcloak.dmi'
			ter_clr="silver"
			genderstate=1
			worth = 40
			desc = "The Relforsian Cloak is a time-honored garment of inland Relforsian culture. It functions as a dependable \
			and hardy cloak, and is even commonly seen on the wealthy and affluent. Like other pieces of clothing made in the \
			peninsular nation, the crossing patterns are reminiscent of Relforsian architecture."

	hrobe
		name="hooded robe"
		icon='robe.dmi'
		genderstate=1
		icon_state="robe hood"
		icon_state2="robe"
		wornon=list("cloak","headgear")
		wornon2=list("cloak")
		sec_clr="black"
		desc="A hooded robe. Very loose, so it fits almost any figure."
		worth = 20
	cowl
		icon='cowl.dmi'
		icon_state="cowl"
		wornon=list("cloak","neck")
		sec_clr="black"
		desc="An elegant cloth cape with an extended collar. Prized by young magicians and nobles for its dramatic design."
		worth = 35
	cape
		icon='cape.dmi'
		icon_state="cape"
		wornon=list("cloak")
		sec_clr="black"
		worth = 20
		desc="A fashionable piece of cloth to drape about ones shoulders."
		OreCape
			name="Orecrestian cape"
			icon='orecape.dmi'
			worth = 30
		RelCape
			name="Relforsian cape"
			icon='relcape.dmi'
			worth = 30
	underwear
		icon='undergarments.dmi'
		desc="This is a typical undergarment."
		bra
			icon_state="bra"
			icon_state2="bra strapless"
			gender="female"
			wornon=list("underweartop")
			wornon2=list("underweartop")
			worth = 10
		corset
			icon_state="corset"
			icon_state2="corset cupless"
			gender="female"
			wornon=list("vest")
			wornon2=list("vest")
			worth = 25
			desc="This corset can be worn as an undergarment, or over a blouse or other article of clothing as a fashion statement."
		panties
			icon_state="panties"
			gender="female"
			wornon=list("underwearbottom")
			worth = 10
		briefs
			name="boxers"
			icon_state="briefs"
			gender="male"
			wornon=list("underwearbottom")
			worth = 10
			icon_state2="briefs head"
			wornon2=list("headgear")
	facial
		wornon=list("face")
		masque
			icon='masque.dmi'
			icon_state="masque"
			worth = 10
		monocle
			icon='monocle.dmi'
			icon_state="monocle"
			icon_state2="monocle l"
			wornon2=list("face")
			worth = 40
		headband
			icon='headband.dmi'
			icon_state="headband"
			icon_state2="headband2"
			wornon=list("crown")
			wornon2=list("crown")
			worth = 5
		eyepatch
			icon='eyepatch.dmi'
			icon_state="eyepatch"
			icon_state2="eyepatch r"
			wornon2=list("face")
			worth = 10
		bandana
			icon='bandana.dmi'
			icon_state="bandana1"
			icon_state2="bandana2"
			wornon=list("crown")
			wornon2=list("face")
			worth = 10
	hat
		wornon=list("headgear")
		pointy
			icon='pointyhat.dmi'
			name="pointy hat"
			sec_clr="black"
			icon_state="floppy"
			icon_state2="pointy"
			wornon2=list("headgear")
			ydiff=2
			desc="A wide brimmed hat with a pointed tip. Great for keeping out of the sun and getting attention."
			worth = 25
		Lohr
			icon='lohrhat.dmi'
			name="Lohrian hat"
			sec_clr="white"
			icon_state="hat"
			icon_state2="hat2"
			wornon2=list("headgear")
			ydiff=0
			worth = 40
		RelTricorne
			name="Relforsian tricorne"
			sec_clr="blue"
			icon='reltricorne.dmi'
			icon_state="tricorne"
			worth = 60


