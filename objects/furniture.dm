obj/furniture
	var/tmp/mob/User
	var/owner
	var/breakitup=1.5
	New(loc,pclr,sclr,tclr)
		while(initializing){sleep(10)}
		if(pclr){pri_clr=pclr}
		if(sclr){sec_clr=sclr}
		if(tclr){ter_clr=tclr}
		LightInitialize("[initial(icon)]")
		if(dir==1)
			infront=1
		if(breakitup&&pixel_y>0)
			var/index="furniture_[initial(icon)];[icon_state];[type];[pixel_y]"
			if(!emptyicons[index])
				if(!iconlist["[index];top"])
					var/icon/TopIcon=new(icon,icon_state)
					TopIcon.Shift(2,32-pixel_y)
					if(!EmptyIcon(TopIcon,index,icon_state))
						iconlist["[index];top"]=TopIcon
			if(emptyicons[index]==-1&&iconlist["[index];top"])
				var/image/Top=new(iconlist["[index];top"],,icon_state,layer+breakitup,dir)
				Top.pixel_y=32-pixel_y
				overlays+=Top

		spawn(100)
			var/floor=GetFloor()
			for(var/n in list(1,2,4,8))
				if(((stopdirs&n)==n)||density)
					var/turf/t=get_step(src,n)
					if(t)
						SetAccess(turn(n,180),t.x,t.y,t.z,floor,null)
					SetAccess(n,x,y,z,floor,null)

	Leaving(atom/O,dd=0)
		if(!dd) dd=O.dir
		if(ismob(O)&&(stopdirs&dd)==dd)
			return 0
		return 1
	Coming(atom/O,dd=0)
		if(!dd) dd=get_dir(O,src)
		if(!dd) dd=O.dir
		if(ismob(O)&&(stopdirs&(turn(dd,180)))==(turn(dd,180)))
			return 0
		return 1
	DblClick()
		..()
		if(src in view(1,usr))
			Use()
	verb/Use()
		set src in view(1,usr)
		set category=null
		set hidden=1
	icon='furniture.dmi'
	layer=3
	invisibility=1
	screen
		icon_state="screen";pixel_y=28
		stopdirs=1
	endtable
		icon_state="endtable"
		name="endtable"
		pixel_y=8
		l{pixel_x=-9}
		r{pixel_x=8}
		stopdirs=1
	winerack
		name="wine rack"
		icon_state="winerack"
		l{icon_state="winerackl"}
		r{icon_state="winerackr"}
		stopdirs=1
	mirror
		icon='mirror.dmi'
		icon_state="1"
	counter
		name="counter"
		icon_state="counter"
		pixel_y=20
		stopdirs=1
	chair
		name="chair"
		icon_state="chair"
		pixel_y=10
		breakitup=0
		New()
			..()
			spawn(110)
				var/turf/t=get_step(src,turn(dir,180))
				if(t)
					SetAccess(dir,t.x,t.y,t.z,GetFloor(),src,"sitting")
		var/seating
		bench
			name="bench"
			icon_state="bench"
			stopdirs=1
			Leaving(O)
				if(ismob(O))
					if(O:dir==turn(dir,180)&&!seating)
						Seat(O)
						return 0
					else if(seating==O&&O:dir==dir)
						seating=null
						O:tmpmisc["sitting"]=null
						O:pixel_x=0
						O:pixel_y=0
						O:density=1
						O:layer=round(O:layer)
						O:Adjust()
						return 0
					else if(seating==O&&O:dir in list(turn(dir,90),turn(dir,-90)))
						for(var/obj/furniture/chair/bench/BB in get_step(src,O:dir))
							if(BB.GetFloor()==GetFloor()&&!BB.seating)
								BB.Seat(O)
					else if(seating!=O)
						return 1
				return ..()

			north
				dir=1
				layer=5
				pixel_y=-3
				stopdirs=2
			east
				dir=4
				pixel_x=-12
				pixel_y=5
				stopdirs=8
			west
				dir=8
				pixel_x=12
				pixel_y=5
				stopdirs=4

		north
			dir=1
			layer=5
			pixel_y=-3
		east
			dir=4
			pixel_x=-12
			pixel_y=5
		west
			dir=8
			pixel_x=12
			pixel_y=5
		proc/Seat(M)
			if(M in realview(1,src))
				if(!seating&&abs(M:layer-layer)<3)
					if(M:tmpmisc["sitting"])
						if(M:dir==turn(dir,180)) return
						var/obj/o=M:tmpmisc["sitting"]
						o:seating=null
						M:tmpmisc["sitting"]=null
						M:pixel_x=0
						M:pixel_y=0
						M:density=1
						M:layer=round(M:layer)
						M:Move(loc,,1)
					else
						M:loc=loc
					if(dir==1)
						M:layer+=0.45
					else if(dir==2)
						M:layer+=0.15
						M:pixel_y+=6+pixel_y
					else if(dir==4)
						M:layer+=0.15
						M:pixel_x-=15
						M:pixel_y+=3+pixel_y
					else if(dir==8)
						M:layer+=0.15
						M:pixel_x+=15
						M:pixel_y+=3+pixel_y
					M:tmpmisc["sitting"]=src
					M:density=1
					M:dir=dir
					for(var/obj/furniture/table/t in loc)
						if(abs(t:layer-layer)<3)
							M:SwapContainer(t)
					M:Adjust()
					seating=M
					return 1
				else
					if(seating==M)
						for(var/obj/furniture/table/t in loc)
							if(abs(t:layer-layer)<3)
								M:SwapContainer(t)
					return 0
		proc/Unseat(mob/MM)
			seating=null
			MM.tmpmisc["sitting"]=null
			MM.pixel_x=0
			MM.pixel_y=0
			MM.density=1
			MM.layer=round(MM.layer)


	table
		name="table"
		icon_state="table"
		density=1
		stopdirs=0
		layer=4.25
		var/list/tabletop[]=list("1"=list(),"2"=list(),"4"=list(),"8"=list(),"0"=list())
		var/list/pieces[]=list()
		/*proc/IsPrimary()
		proc/GetSitters()
			var/list/mob/sitters[]=list()
			for(var/mob/M in loc)*/
		proc/GetVacancy(mob/M)
		proc/FindObj(obj/O)
			for(var/v in list(1,2,4,8,0))
				var/tmp/list/L=tabletop["[v]"]
				if(L.Find(O))
					return v
			return -1

		proc/GetObjs(d)
			var/list/L=new /list()
			for(var/obj/O in tabletop["[d]"])
				if(O in contents)
					L+=O
				else
					tabletop["[d]"]-=O
			return L

		Bumped(O)
			if(ismob(O)&&(!O:misc["AI_WalkTo"]||O:misc["AI_WalkTo"]==src))
				for(var/obj/furniture/chair/c in loc)
					if(abs(c:layer-layer)<4)
						if(c:dir==O:dir&&!c:seating)
							c:Seat(O)
							break


		Entered(O,d)
			// If everything else passes
			..()
			if(!d) d=0
			var/found=FindObj(O)
			if(found>=0)
				tabletop["[found]"]-=O
			tabletop["[d]"]+=O
			return 1

/*		Exit(O)
			// If everything else passes
			if(..())
				tabletop["[FindObj(O)]"]-=O
				return 1*/
	misc
		New()
		layer=1
	bed
		name="bed"
		icon='beds.dmi'
		icon_state="bed1"
		pri_clr="none"
		stopdirs=3
		New()
			..()
			if(pri_clr=="none")
				for(var/obj/furniture/bed/b in get_step(src,8)){if(b:pri_clr&&b.GetFloor()==GetFloor()){pri_clr=b:pri_clr}}
			if(pri_clr=="none")
				for(var/obj/furniture/bed/b in get_step(src,4)){if(b:pri_clr&&b.GetFloor()==GetFloor()){pri_clr=b:pri_clr}}
			if(pri_clr=="none")
				pri_clr=pick("blue","dark blue","light blue","cyan","brown",\
				"red","light red","dark red","orange","green","light green","dark green",\
				"white","black","gray")

			if(!iconlist["[initial(icon)]_[pri_clr];[sec_clr]"])
				var/icon/i=new(icon)
				i=swapcolors(i,pri_clr)
				iconlist["[initial(icon)]_[pri_clr];[sec_clr]"]=i
			var/image/I=new(iconlist["[initial(icon)]_[pri_clr];[sec_clr]"],"blanket1");I.layer=layer+2;overlays+=I
			I=new(icon,"[icon_state]head");I.layer=layer+2;I.pixel_y=32;overlays+=I
			I=new(icon,"[icon_state]foot");I.layer=layer+2;I.pixel_y=-4;overlays+=I

	winerack
		name="wine rack"
		icon_state="winerack"
		l
			icon_state="winerackl"
		r
			icon_state="winerackr"

	light
		icon='lights.dmi'
		layer=3.1
		var/on=1
		var/intensity=7
		var/increment=2
		var/color_
		New(){..();while(initializing){sleep(10)}sleep(50);if(on){on=0;Use()}}
		Use()
			set hidden=0
			User=null
			if(!on){icon_state="[icon_state]on";LightCircle(src,intensity,increment,,color)}
			else{icon_state=initial(icon_state);DarkCircle(src,intensity,increment,,color)}
			on=abs(on-1)
		lamp
			name="lamp"
			icon_state="lamp"
			stopdirs=1
			street_lamp
				on=0
		hanging
			layer=5.5
			icon_state="hanging"
		brazier
			icon_state="brazier"
			stopdirs=1

// These objects are used for sorting table contents
def/abstract/tablespace
	parent_type=/area
	New()
		tag="[desc]"
		..()
	/*proc/MoveObj(mob/M)
		if(name=="shared") return 0
		else return M.dir*/
	Shared_Tablespace
		desc="Shared Tablespace"
	Personal_Tablespace
		desc="Personal Tablespace"

