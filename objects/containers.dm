obj/furniture/proc/UpdateAppearance()
obj/furniture/container
	New()
		..()
		while(initializing){sleep(10)}
		if(istext(owner))
			owner=locate(owner)
		if(istype(owner,/map/generator))
			owner:containers+=src
		if(owner)
			var/ex=4
			var/yi=4
			var/floor=GetFloor()
			while(ex>=-4)
				while(yi>=-4)
					var/map/E=locate(/map/building/exit_marker) in locate(x+ex,y+yi,z)
					if(!E||abs(E.layer-layer)>3)
						stores["x[x+ex]y[y+yi]z[z]l[floor]"]=owner:tag
					yi--
				yi=4
				ex--
		if(autostock)
			autostock=rand(0,9)
			var/list/Full[]=list()
			for(var/vv in stocktypes)
				Full["[vv]"]=100
				for(var/xx in typesof(vv))
					Full["[xx]"]=100
			if(!Full.len) return
			else stocktypes=Full
			GameController.AddReceiver(src,3)
		Stock()
	Leaving(M,dd=0)
		..()
		if(!dd)
			dd=M:dir
		if(ismob(M)&&dd==turn(dir,180))
			if(!searching&&Open(M))
				searching=M
				M:SwapContainer(src)
				while(searching){sleep(10)}
				Close()
			else if(searching&&searching!=M)
				usr<<"Someone else is currently accessing [src]."
			return 0
		else if(ismob(M))
			if(searching==M)
				searching=null
				M:SwapContainer()
		return 1
	Coming(M,dd=0)
		..()
		if(ismob(M))
			if(!dd)
				dd=M:dir
			if((dir==dd))
				return 0
		return 1
	var/capacity=20
	var/shop=0
	var/lock
	var/lockdificulty=50
	var/searching
	var/autostock=0
	var/randomize=0
	var/stocknum=10
	var/list/stocktypes[]=list()
	var/list/allowedtypes[]=list()

	icon='container.dmi'
	icon_state="smallchestc"
	stopdirs = 1
	proc/Open(M)
		var/closed=0
		if(copytext(icon_state,lentext(icon_state),lentext(icon_state)+1)=="c"){closed=1}
		if(lock&&closed)
			if(locate(lock) in M)
				M<<"You unlock [src] with [locate(lock) in M]."
			else
				M<<"[src] is locked and you don't have the key."
				return 0
		else if(!closed)
			return 0
		icon_state="[copytext(icon_state,1,lentext(icon_state))]"
		return 1
	proc/Close()
		var/closed=0
		if(copytext(icon_state,lentext(icon_state),lentext(icon_state)+1)=="c"){closed=1}
		if(!closed)
			icon_state="[icon_state]c"

	proc/Stock()
		if(!stocktypes.len) return
		if(randomize)
			for(var/atom/A in contents)
				del A
		while(contents.len<stocknum)
			var/list/weightedstock=stocktypes
			for(var/atom/AA in src)
				if("[AA.type]" in weightedstock)
					weightedstock["[AA.type]"]=max(weightedstock["[AA.type]"]-15,1)
			var/picked=text2path(pickweight(weightedstock))
			weightedstock["[picked]"]=max(weightedstock["[picked]"]-15,1)
			//new picked(src)
			var/pri
			var/sec
			var/tri
			if(picked in typesof(/E/clothes))
				pri=pick("red","green","dark red","dark green","light red","light green","light blue","blue","gray","black",\
					"white","dark blue","cyan","brown")
				sec=pick("red","green","dark red","dark green","light red","light green","light blue","blue","gray","black",\
					"white","dark blue","cyan","brown")
			else if(picked in typesof(/obj/G/dye))
				pri=pick("red","blue","green","orange","yellow","purple","brown","gray","white","black")
			new picked(src,pri,sec,tri)
		UpdateAppearance()
	EventCycle(world_time)
		if(world_time/6000==round(world_time/6000)&&(world_time/6000)%10==autostock)
			Stock()
	chest
		name="chest"
		small
			capacity=3
			pixel_y=16
		medium
			icon_state="medchestc"
			capacity=5
			pixel_y=13
		large
			icon_state="bigchestc"
			capacity=10
			pixel_y=10
	crate
		icon_state="cratec"
		capacity=10
		pixel_y=10
	shelf
		icon_state="shelf"
		name="shelf"
		capacity=10
		icon='furniture.dmi'
		Open(M) return 1
		Close() return 1
		manuscript_shelf
			allowedtypes=list(/obj/G/readable/manuscript)
			stocktypes=list(/obj/G/readable/manuscript)
			autostock=1
		bookshelf
			icon_state="bookshelfc"
			name="bookshelf"
			capacity=50
			allowedtypes=list(/obj/G/readable/book)
			stocktypes=list(/obj/G/readable/book/unofficial)
			autostock=1
			randomize=1
			var
				minscore=10
				negscore=0
				author=null
				title=null
				list/genres=list()
			best_sellers
				name="Best Sellers"
				minscore=50
				stocktypes=list(/obj/G/readable/book/unofficial)
			general_titles
				name="General Titles"
				minscore=10
				stocktypes=list(/obj/G/readable/book/unofficial)
			new_titles
				name="New Releases"
				minscore=10
				negscore=1
				stocktypes=list(/obj/G/readable/book/unofficial)
			Stock()
				if(!stocktypes.len) return
				var/nn=0
				if(randomize)
					for(var/atom/A in contents)
						del A
				while(contents.len<stocknum&&nn<stocknum)
					var/picked
					picked=text2path("[pick(stocktypes)]")
					//new picked(src)
					if(picked in typesof(/obj/G/readable/book/unofficial))
						new picked(src,,title,author,null,((genres.len)?(pick(genres)):(null)),minscore,negscore)
					else
						new picked(src)
					nn++
				UpdateAppearance()


		clothes_shelf //no unique graphic at this point
			capacity=20
			autostock=1
			stocktypes=list(/E/clothes/shirt,/E/clothes/pants,/E/clothes/skirt/OreSkirt,\
				/E/clothes/cloak,/E/clothes/vest,/E/clothes/hrobe,\
				/E/clothes/cape,/E/clothes/coat/LohrJacket,/E/clothes/coat/OreJacket,/E/clothes/coat/RelJacket,\
				/E/clothes/cowl,/E/clothes/dress/OreDress,\
				/E/clothes/apron,/E/clothes/facial/eyepatch,/E/clothes/facial/headband,/E/clothes/facial/masque,\
				/E/clothes/hat/pointy,/E/clothes/facial/monocle,/E/clothes/underwear/bra,/E/clothes/underwear/briefs,\
				/E/clothes/underwear/panties,/E/clothes/underwear/corset,/E/clothes/hat/Lohr,/E/clothes/hat/RelTricorne,\
				/E/handwear/gloves)
	rack
		capacity=10
		icon='furniture.dmi'
		name="rack"
		autostock=1
		Open(M) return 1
		Close() return 1
		weapon_rack
			icon_state="weapon rack"
			allowedtypes=list(/E/weapon)
			stocktypes=list(/E/weapon/bastard_sword/Iron,/E/weapon/bastard_sword/Steel,\
				/E/weapon/dagger/Iron,/E/weapon/dagger/Steel,\
				/E/weapon/fist_mace/Steel,\
				/E/weapon/halberd/Iron,/E/weapon/halberd/Steel,\
				/E/weapon/hatchet/Iron,/E/weapon/hatchet/Steel,
				/E/weapon/jyen/Steel,/E/weapon/jyen/Silver,\
				/E/weapon/longsword/Iron,/E/weapon/longsword/Steel,\
				/E/weapon/mace/Iron,/E/weapon/mace/Steel,\
				/E/weapon/morningstar/Iron,/E/weapon/morningstar/Steel,\
				/E/weapon/sarmolok/Iron,/E/weapon/sarmolok/Steel,\
				/E/weapon/scimitar/Iron,/E/weapon/scimitar/Steel,\
				/E/weapon/shortsword/Iron,/E/weapon/shortsword/Steel,\
				/E/weapon/virago/Iron,/E/weapon/virago/Steel,\
				/E/weapon/spear/Iron,/E/weapon/spear/Steel,\
				/E/weapon/waraxe/Iron,/E/weapon/waraxe/Steel,\
				/E/weapon/warcleaver/Iron,/E/weapon/warcleaver/Steel,\
				/E/weapon/darcleaver/Iron,/E/weapon/darcleaver/Steel,\
				/E/weapon/jyenfalchion/Iron,/E/weapon/jyenfalchion/Steel,\
				/E/weapon/battleaxe/Iron,/E/weapon/jyenfalchion/Steel,\
				/E/weapon/warhammer/Iron,/E/weapon/warhammer/Steel,\
				/E/weapon/warhammer/Steel)
			UpdateAppearance()
				overlays=null
				var/list/used[]=list()
				for(var/vv=1 to 6)
					for(var/E/weapon/W in src)
						if(!(W in used)&&"rack" in icon_states(W.icon))
							var/icon/I1=icon(W.icon,"rack")
							var/icon/I2=icon(W.icon,"rack")
							I1.Shift(1,12)
							I2.Shift(2,20)
							var/tmp/image/Ib=image(I1,,"rack",layer+0.1)
							var/tmp/image/It=image(I2,,"rack",layer+2)
							It.pixel_y=32
							Ib.pixel_x=(3.5-vv)*4
							It.pixel_x=(3.5-vv)*4
							overlays+=Ib
							overlays+=It
							used+=W
							break
		armor_rack
			icon_state="armor racks"
			allowedtypes=list(/E/cuirass,/E/footwear,/E/shield,/E/greaves,/E/pauldrons,/E/handwear,/E/headgear)
			stocktypes=list(\
				/E/shield/buckler/Iron,/E/shield/buckler/Steel,\

				/E/footwear/boots/Iron,\
				/E/footwear/boots/Steel,\

				/E/cuirass/leath/Leath,/E/cuirass/leath/RelLeath,\
				/E/cuirass/scale/Iron,/E/cuirass/scale/Steel,\
				/E/cuirass/scale/OreScale,\
				/E/cuirass/chain/Iron,/E/cuirass/chain/Steel,\
				/E/cuirass/plate/Iron,/E/cuirass/plate/Steel,\
				/E/cuirass/plate/OrePlate,\
				/E/cuirass/plate/RelPlate,\
				/E/cuirass/plate/SFPlate,\
				/E/cuirass/plate/GFPlate,\

				/E/greaves/leath/Leath,\
				/E/greaves/scale/Iron,/E/greaves/scale/Steel,\
				/E/greaves/chain/Iron,/E/greaves/chain/Steel,\
				/E/greaves/plate/Steel,/E/greaves/plate/Iron,\

				/E/pauldrons/Iron,/E/pauldrons/Steel,\
				/E/pauldrons/SFPaul,/E/pauldrons/GFPaul,\
				/E/handwear/gauntlets/Iron,/E/handwear/gauntlets/Steel,\

				/E/headgear/helmet/Iron,/E/headgear/helmet/Steel,\
				/E/headgear/helmet/SFHelm,/E/headgear/helmet/GFHelm,\
				/E/headgear/helmet/OreHelm)
			UpdateAppearance()
				overlays=null
				var/list/taken[]=list()
				// This rack could be used for clothing items, too.
				for(var/E/W in src)
					// Helmets
					if(("headgear" in W.wornon)&&("rack" in icon_states(W.icon)))
						if("helm" in taken)
							if("helm2" in taken||!findtext(icon_state,"racks")) continue
							taken+="helm2"
							var/icon/I1=icon(W.icon,"rack")
							var/icon/I2=icon(W.icon,"rack")
							I1.Shift(1,8)
							I2.Shift(2,24)
							var/tmp/image/Ib=image(I1,,"rack",layer+0.5)
							var/tmp/image/It=image(I2,,"rack",layer+2)
							It.pixel_y=32
							Ib.pixel_x=8
							It.pixel_x=8
							overlays+=Ib
							overlays+=It
						else
							taken+="helm"
							var/icon/I1=icon(W.icon,"rack")
							var/icon/I2=icon(W.icon,"rack")
							I1.Shift(1,8)
							I2.Shift(2,24)
							var/tmp/image/Ib=image(I1,,"rack",layer+0.5)
							var/tmp/image/It=image(I2,,"rack",layer+2)
							It.pixel_y=32
							if(findtext(icon_state,"racks"))
								Ib.pixel_x=-8
								It.pixel_x=-8
							overlays+=Ib
							overlays+=It
					// Chest pieces
					if(("chestarmor" in W.wornon)&&("rack" in icon_states(W.icon)))
						if("chest" in taken)
							if("chest2" in taken||!findtext(icon_state,"racks")) continue
							taken+="chest2"
							var/icon/I1=icon(W.icon,"rack")
							var/tmp/image/Ib=image(I1,,"rack",layer+0.4)
							Ib.pixel_x=8
							overlays+=Ib
						else
							taken+="chest"
							var/icon/I1=icon(W.icon,"rack")
							var/tmp/image/Ib=image(I1,,"rack",layer+0.4)
							if(findtext(icon_state,"racks"))
								Ib.pixel_x=-8
							overlays+=Ib
					if(("legarmor" in W.wornon)&&("rack" in icon_states(W.icon)))
						if("leg" in taken)
							if("leg2" in taken||!findtext(icon_state,"racks")) continue
							taken+="leg2"
							var/icon/I1=icon(W.icon,"rack")
							var/tmp/image/Ib=image(I1,,"rack",layer+0.3)
							Ib.pixel_x=8
							overlays+=Ib
						else
							taken+="leg"
							var/icon/I1=icon(W.icon,"rack")
							var/tmp/image/Ib=image(I1,,"rack",layer+0.3)
							if(findtext(icon_state,"racks"))
								Ib.pixel_x=-8
							overlays+=Ib
					if(("footwear" in W.wornon)&&("rack" in icon_states(W.icon)))
						if("boots" in taken)
							if("boots2" in taken||!findtext(icon_state,"racks")) continue
							taken+="boots2"
							var/icon/I1=icon(W.icon,"rack")
							var/tmp/image/Ib=image(I1,,"rack",layer+0.4)
							Ib.pixel_x=8
							overlays+=Ib
						else
							taken+="boots"
							var/icon/I1=icon(W.icon,"rack")
							var/tmp/image/Ib=image(I1,,"rack",layer+0.4)
							if(findtext(icon_state,"racks"))
								Ib.pixel_x=-8
							overlays+=Ib
					if(("ritem" in W.wornon)&&("rack" in icon_states(W.icon)))
						if("shield" in taken)
							if("shield2" in taken||!findtext(icon_state,"racks")) continue
							taken+="shield2"
							var/icon/I1=icon(W.icon,"rack")
							var/tmp/image/Ib=image(I1,,"rack",layer+0.5)
							Ib.pixel_x=8
							overlays+=Ib
						else
							taken+="shield"
							var/icon/I1=icon(W.icon,"rack")
							var/tmp/image/Ib=image(I1,,"rack",layer+0.5)
							if(findtext(icon_state,"racks"))
								Ib.pixel_x=-8
							overlays+=Ib
					if(("rshoulder" in W.wornon)&&("rack" in icon_states(W.icon)))
						if("rshoulder" in taken)
							if("rshoulder2" in taken||!findtext(icon_state,"racks")) continue
							taken+="rshoulder2"
							var/icon/I1=icon(W.icon,"rack")
							var/tmp/image/Ib=image(I1,,"rack",layer+0.45)
							Ib.pixel_x=8
							overlays+=Ib
						else
							taken+="rshoulder"
							var/icon/I1=icon(W.icon,"rack")
							var/tmp/image/Ib=image(I1,,"rack",layer+0.45)
							if(findtext(icon_state,"racks"))
								Ib.pixel_x=-8
							overlays+=Ib

		wine_rack
			icon_state="winerack"
			icon='furniture.dmi'
			allowedtypes=list(/obj/G/vessel/bottle,/obj/G/vessel/vial,/obj/G/vessel/flask)
			Open(M) return 1
			Close() return 1
	barrel
		icon_state="barrelc"
		capacity=8
		pixel_y=10
	wardrobe
		icon_state="wardrobec"
		allowedtypes=list(/E)
		name="wardrobe"
		capacity=20
		pixel_y=20
		layer=3
		n
			dir=1
			pixel_y=-6
			layer=5



obj/G/container
	icon='packs.dmi'
	gettable=1
	var/open=0
	var/list/allowedtypes[]=list()
	worth=10
	//suffix="+"
	Click()
		if(src in usr)
			if(open)
				Close(usr)
				usr.SwapContainer()
			else
				Open(usr)
				usr.SwapContainer(src)
	proc
		Open(mob/M)
			//suffix="-"
			if(!open)
				icon_state="[icon_state]o"
				open=1
		Close(mob/M)
			//suffix="+"
			if(open)
				icon_state=initial(icon_state)
				open=0
	backpack
		icon_state="backpack"
		pri_clr="brown"
		dyeable=7

