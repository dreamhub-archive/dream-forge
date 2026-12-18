#define WALLTOP_TRANSPARENCY 125
atom/var/tmp/underwater=0
map/var/tmp/texture
map/invisibility=1
map/natural/invisibility=1
turf/map/invisibility=1
map/building/wall
	layer=2.8
	var/obj/top=null
	name="wall"
	density=1
	infront=1
	icon_state="wall1"
	Initialize()
		..()
		if(!istype(src,/map/building/wall/sidewall))
			for(var/map/building/wall/w in get_step(src,1))
				if(abs(w:layer-layer)<2.8)//&&!istype(w,/map/building/wall/sidewall))
					top=null
			if(findtext("[top]","/map")&&!istype(src,/map/building/wall/sidewall))
				new top(get_step(src,1),2,((GetFloor()-1)*6)+2.8,pri_clr,sec_clr,ter_clr)
		var/floor=GetFloor()
		for(var/n in list(1,2,4,8))
			var/turf/t=get_step(src,n)
			if(((stopdirs&n)==n)||density)
				if(t)
					SetAccess(turn(n,180),t.x,t.y,t.z,floor,null)
					SetAccess(n,x,y,z,floor,null)
	arch
		icon_state="arch1"
		density=0
		layer=5.5
	sidewall
		icon='walltop.dmi'
		icon_state="base"
		autojoin=0
		maskstate="0"

		ReSwapColors()
			..()
			AutoJoin()
		SetAutoJoin()
			for(var/v in list(1,2,4,8,5,6,9,10))
				var/found=0
				var/turf/t=get_step(src,v)
				if(!t||t.type==/turf)
					found=1
				for(var/map/m in t)
					if(m.invisibility<50)//&&m.GetFloor()==GetFloor()) // See if the same floor looks better
						found=0
					if(m.GetFloor()==GetFloor())
						if(istype(m,/map/building/wall/sidewall))
							found=1
							// Innefficiency could be corrected here with some effort.
							break
				if(!found)
					if(v in list(5,6,9,10))
						if((autojoin&dirbits[turn(v,-45)])==dirbits[turn(v,-45)]||(autojoin&dirbits[turn(v,45)])==dirbits[turn(v,45)])
							found=1

				if(!found)
					if((autojoin&dirbits[v])!=dirbits[v])
						autojoin|=dirbits[v]
			AutoJoin()
		AutoJoin()
			underlays -= underlays
			overlays -= overlays
			if(autojoin<0 || length(icon_states(icon)) < 2) return 0
			var/icon/I1=iconlist["[type];[autojoin];top;[pri_clr];[sec_clr];[ter_clr]"]
			var/icon/I2=iconlist["[type];[autojoin];bottom;[pri_clr];[sec_clr];[ter_clr]"]
			if(!I1)
				I1=icon(icon,"0")
				for(var/v in list(1,2,4,8,16,32,64,128,5,20,65,80))
					if((autojoin&v)==v)
						I1.Blend(icon(icon,"[v]"),ICON_OVERLAY)
				I1.SwapColor(rgb(255,255,255,255),null)
				I2=icon(I1)
				I2.SwapColor(null,rgb(1,1,1,255))
				I2.SwapColor(rgb(0,0,0,255),null)
				I1.Blend(rgb(0,0,0,WALLTOP_TRANSPARENCY),ICON_SUBTRACT)
				iconlist["[type];[autojoin];top;[pri_clr];[sec_clr];[ter_clr]"]=I1
				iconlist["[type];[autojoin];bottom;[pri_clr];[sec_clr];[ter_clr]"]=I2
			underlays+=image(icon,,"0",layer-1.8,) // layer-1.8
			icon=I2
			overlays+=image(I1,,,layer+2.9,)

		New(loc,d,l,pri,sec,ter)
			..()
			if(initializing==2) //This only happens during /map and /turf/map initialization
				if(l)
					layer=l
					if(!(z in exteriors))
						invisibility=GetFloor()
				density=0
			else if(!l)
				spawn(1)
					var/found=0
					for(var/map/building/wall/w in get_step(src,1))
						if(w.layer==layer)
							found=1
					if(!found)
						var/map/building/wall/sidewall/s=new type(get_step(src,1),2,layer,pri_clr,sec_clr,ter_clr)
						s.density=0
						s.layer=layer
						s.invisibility=invisibility
			ReSwapColors(pri,sec,ter)
		doorway
			density=0
			icon_state="doorway"

obj/shade
	icon='shade.dmi'
	name=""
	layer=6
	mouse_opacity=0
	/*overwall
		pixel_y=32
		New(obj/L,l,i){invisibility=L.invisibility;layer=l;L.overlays+=src;var/obj/shade/s50/s=new();\
		s:invisibility=invisibility;s:pixel_y=32;s:layer=layer+2.9;L.overlays+=s;del s;del src}*/
	overwall
		New(L,l,i){loc=L;invisibility=i;layer=l;var/obj/shade/s25/s=new();\
		s:invisibility=invisibility;s:layer=layer+2.9;src:overlays+=s}
	s50
		icon_state="50"
		layer=5
	s25
		icon_state="25"
		layer=5
