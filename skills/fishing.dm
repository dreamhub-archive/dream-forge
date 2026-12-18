var/global/list/fishtypes=list("Blue Acoutia","Freshwater Poru","Silver Froghorn",\
	"Red Makorn","Koal Fish")
E
	fishing_rod
		icon='fishingrod.dmi'
		icon_state="rod"
		pri_clr="brown"
		wornon=list("ritem","litem","weapon")
		MouseDrop(over,Loc,nLoc)
			if(loc==usr&&!usr.tmpmisc["skillgame"]&&!usr.tmpmisc["swimming"]&&\
				(istype(over,/map/natural/water/surface)||istype(over,/map/natural/water/shallow))&&\
				PathOf(/map/natural/water,over:loc,usr.loc,0))
				if(equipped||(loc==usr&&!istype(over,/obj/G/container)&&Equip(usr)))
					if(over:GetFloor()==usr.GetFloor())
						usr.setDir(over)
						if(usr.reflection)
							usr.reflection.dir=usr.dir
						var/obj/fx/lure/o=new(nLoc,over:icon,usr)
						usr.tmpmisc["fishing"]=o
						o.layer=usr.layer
						flick("plunk",o)
						o.invisibility=usr.invisibility
						usr<<"You cast your line."
					else
						..()
				else
					if(loc==usr&&!istype(over,/obj/G/container))
						usr<<"You cannot equip that now."
				..()
			else
				..()
		Unequip(mob/M)
			if(..())
				if(M.tmpmisc["fishing"])
					var/obj/fx/lure/l=M.tmpmisc["fishing"]
					del l
					M.stuck=0
				return 1

proc/PathOf(type,turf/start,turf/end,complete) // complete is not used yet
	while(start!=end)
		if(!(locate(type) in start))
			return 0
		start.setDir(end)
		start=get_step(start,start.dir)
	return 1
proc/ExistsAtFloor(type,loc,floor) // complete is not used yet
	var/map/aa = (locate(type) in loc)
	if(aa&&aa.GetFloor() == floor)
		return 1
	return 0

obj
	fx
		lure
			var/mob/owner
			icon='water.dmi'
			icon_state="lure"
			var/obj/G/raw/fish/fish
			New(L,icon/i,mob/M)
				..()
				icon=i
				owner=M
				owner:SwapFocus(src)
				owner=M


obj/G
	raw
		stackable=1 // This was 2, but I can't find any reason why...
		fish
			Combine(obj/G/raw/fish/O,amnt,newobject)
				if(newobject&&amnt==amount)
					O.size = round(size, 0.01)
				else
					var/tmp/smod=size/amount*amnt
					O.size+=smod
					size-=smod
					size = round(size, 0.01)
					O.size = round(O.size, 0.01)
			Update_Suffix()
				if(amount)
					suffix="[amount]; avg. size: [round(size/amount,0.01)]"
					worth=round(round(size/amount,0.01)*baseworth)
			amount=1
			worth=0
			var/baseworth=1
			var/biggest=0
			var/size=0
			icon='fish.dmi'
			New(l,mob/L,smod=0)
				if(name=="fish")
					del src
				else
					var/s=0
					loc=l
					if(ismob(L))
						s+=rand(1,L:getSkillLevel("Fishing")*2.5)
						size+=max(s-smod,rand(1,L:getSkillLevel("Fishing")))+(rand(1,100)/100)
						suffix="[amount]; avg. size: [size] inches \n"
						biggest=size
						// name=pick("Blue Acoutia","Koal Fish","Freshwater Poru","Gugura","Red Makorn","Silver Froghorn")
					else
						size=0
					//spawn(1) UpdateContainers(src,l)
				return ..()
			Blue_Acoutia
				size=6
				icon_state="blue acoutia"
			Freshwater_Poru
				size=2
				baseworth=2
				icon_state="freshwater poru"
			Silver_Froghorn
				size=4
				baseworth=1.25
				icon_state="silver froghorn"
			Red_Makorn
				size=3
				baseworth=1.8
				icon_state="red makorn"
			Koal_Fish
				size=3
				baseworth=2
				icon_state="koal fish"




