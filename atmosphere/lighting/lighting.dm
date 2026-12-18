var/Lighting=8 // 3
var/global/list/PlayersOnMap[]=list()

proc/LightWorld(n)
	set background = 1
	if(n!=Lighting)
		for(var/v in exteriors)
			for(var/turf/t in block(locate(1,1,v),locate(world.maxx,world.maxy,v)))
				if(t.primarypiece&&t.layer>=6&&!t.underwater)
					t.AddLight((1*(10**(n-1)))-(1*(10**(Lighting-1))))
				for(var/map/m in t)
					if(m.primarypiece&&m.layer>=6&&!m.underwater){m:AddLight((1*(10**(n-1)))-(1*(10**(Lighting-1))))}
		Lighting=n
proc/LightMap(zee,n)
	for(var/turf/t in block(locate(1,1,zee),locate(world.maxx,world.maxy,zee)))
		if(t.primarypiece&&!t.underwater)
			t.AddLight((1*(10**(n-1)))-(1*(10**(Lighting-1))))
		for(var/map/m in t)
			if(m.primarypiece&&!m.underwater){m:AddLight((1*(10**(n-1)))-(1*(10**(Lighting-1))))}
proc/LightMod(n) //finds light modifier for a number
	var/num=length(num2text(n,9))-1
	if(n<0) num=0
	if(num>7) num=7
	return num
proc/LightCircle(atom/o,i=6,inc=1,lay,color) //source object, intensity, increment, color
	if(!lay){lay=o.GetFloor()}
	while(o&&!isturf(o)){o=o.loc}
	if(!isturf(o)) return
	for(var/turf/t in getcircle(o,inc+i))
		var/behind=0
		if(o.y>=t.y)
			behind=1
		var/dist=round(distance(o,t),0.5)
		var/l=i
		var/mod=(dist-inc)/0.5
		if(mod>=0)
			l-=mod
		if(l<=1){continue} // Don't bother adding singles? (l==1)
		if(t.primarypiece&&lay==t.GetFloor())
			t:AddLight((1*(10**(l-1))),behind,color)
		else
			for(var/map/m in t)
				if(m.primarypiece&&lay==m.GetFloor())
					m:AddLight((1*(10**(l-1))),behind,color)
proc/DarkCircle(atom/o,i=6,inc=1,lay,color) //source object, intensity, increment, color
	if(!lay){lay=o.GetFloor()}
	while(o&&!isturf(o)){o=o.loc}
	if(!isturf(o)) return
	for(var/turf/t in getcircle(o,inc+i))
		var/behind=0
		if(o.y>=t.y)
			behind=1
		var/dist=round(distance(o,t),0.5)
		var/l=i
		var/mod=(dist-inc)/0.5
		if(mod>=0)
			l-=mod
		if(l<=1){continue} // Don't bother adding singles?
		if(t.primarypiece&&lay==t.GetFloor())
			t:AddLight(-(1*(10**(l-1))),behind,"![color]")
		else
			for(var/map/m in t)
				if(m.primarypiece&&lay==m.GetFloor())
					m:AddLight(-(1*(10**(l-1))),behind,"![color]")

atom/var/tmp/lighting=10000001
atom/var/tmp/maskstate=null
turf/var/tmp/image/lightimage
map/var/tmp/image/lightimage
map/var/tmp/lightingindex
turf/var/tmp/lightingindex
map/var/tmp/shadelayer=0
turf/map/var/tmp/shadelayer=0
atom/movable/var/pri_clr="none"
atom/movable/var/sec_clr="none"
atom/movable/var/ter_clr="none"
atom/var/sourcei
atom/movable/var/tmp/infront=0
map/var/tmp/primarypiece=0
turf/var/tmp/primarypiece=0
atom/proc/AddLight(n,b,color)
	Light(lighting+n,0,color)
atom/proc/Light(n,override=0,color)

turf/Light(n,b=0,color)
	if(!primarypiece||!icon||n==lighting) return 0
	if(!n) n=lighting
	b=b
	// If this space has not been lit yet (should have no lightimage)
	if(!lightimage)
		if(istype(src,/turf/map))
			b+=src:shadelayer
		var/f=GetFloor()
		var/l=f*6+b
		if(primarypiece==2)
			if(!shades["[l]"])
				shades["[l]"]=image('lighting.dmi',,"shade",l)
			lightimage=shades["[l]"]
			lightimage.pixel_x=-pixel_x
			lightimage.pixel_y=-pixel_y
		else
			if(!lightingindex)
				lightingindex+="[sourcei];[icon_state]@"
				for(var/map/mm in loc)
					if(mm.GetFloor()==GetFloor())
						lightingindex+="[sourcei];[icon_state]@"
				lightingindex+="[l]"
			if(!shades["[lightingindex]"])
				var/state=icon_state
				if(maskstate) state=maskstate
				var/icon/I=icon(icon,state)
				if(isicon(I))
					for(var/map/mm in loc)
						if(mm.GetFloor()==GetFloor())
							I.Blend(icon(mm.icon,mm.icon_state),ICON_OVERLAY)
					I.Blend(rgb(0,0,0,255),ICON_MULTIPLY)
					var/icon/I2=icon('lighting.dmi',"shade")
					I2.Blend(I,ICON_ADD)
					shades["[lightingindex]"]=image(I2,,"shade",l)
			lightimage=shades["[lightingindex]"]
		// If there's no lightimage yet, then give up on this piece
		if(!lightimage)
			primarypiece=0
		else
			lightimage.dir=1
			underlays+=lightimage
	lighting=n
	dir=dirbits.Find((2**LightMod(lighting)))

map/Light(n,b=0,color,force=0,triggered=0)
	if(primarypiece<1||!icon||(n==lighting&&!force)) return 0
	if(!n) n=lighting
	if(!lightimage||force)
		if(lightimage) underlays-=lightimage
		var/f=GetFloor()
		b=b+shadelayer
		var/l=f*6+b
		if(primarypiece==2)
			if(!shades["[l]"])
				shades["[l]"]=image('lighting.dmi',,"shade",l)
			lightimage=shades["[l]"]
			lightimage.pixel_x=-pixel_x
			lightimage.pixel_y=-pixel_y
		else
			if(!lightimage)
				for(var/map/mm in loc)
					if(mm!=src&&mm.GetFloor()==GetFloor()&&mm.invisibility==invisibility)
						lightingindex+="[mm.sourcei];[(mm.maskstate)?(mm.maskstate):(mm.icon_state)]@"
				lightingindex+="[sourcei];[(maskstate)?(maskstate):(icon_state)]@"
				lightingindex+="[l]"
			if(!shades["[lightingindex]"])
				var/state=icon_state
				if(maskstate) state=maskstate
				var/icon/I=icon(icon,state)
				if(isicon(I))
					for(var/map/mm in loc)
						if(mm!=src&&mm.GetFloor()==GetFloor()&&mm.invisibility==invisibility)
							I.Blend(icon(mm.icon,(mm.maskstate)?(mm.maskstate):(mm.icon_state)),ICON_OVERLAY)
					if(istype(src,/map/natural/water))
						for(var/II in overlays)
							if("[II:type]"=="/image"&&II:icon_state!="")
								I.Blend(II:icon,ICON_OVERLAY)
					I.Blend(rgb(0,0,0,255),ICON_MULTIPLY)
					var/icon/I2=icon('lighting.dmi',"shade")
					I2.Blend(I,ICON_ADD)
					shades["[lightingindex]"]=image(I2,,"shade",l)
			lightimage=shades["[lightingindex]"]

		// If there's no lightimage yet, then give up on this piece
		if(!lightimage)
			primarypiece=0
		else
			lightimage.dir=1
			underlays+=lightimage
	lighting=n
	dir=dirbits.Find((2**LightMod(lighting)))


mob/Light(n) // Only do this stuff at login...
	..()
	var/icon/i=new(iconlist["[gender][ter_clr]"],hairstyle)
	iAdjust("hair",i)
	i=new(iconlist["[sourcei];[pri_clr];[sec_clr]"],"head")
	iAdjust("head",i)
	Adjust()
atom/movable/Light(n)
	lighting=1001
atom/movable/proc/LightInitialize(txt)
	if(!icon) return 0
	if(!sourcei) sourcei=txt
	if(!sourcei) sourcei="[initial(icon)]"
	ReSwapColors()
atom/movable/var/archivegraphic = 1
atom/movable/proc/ReSwapColors(pri_new,sec_new,tri_new,totrans_new)
	if(pri_new) pri_clr=pri_new
	if(sec_new) sec_clr=sec_new
	if(tri_new) ter_clr=tri_new
	if(totrans_new) totranstype=totrans_new
	var/e=0
	if(istype(src,/E)&&src:equipped&&ismob(loc))
		src:Unequip(loc)
		e=1
	if(!isicon(iconlist["[sourcei];[pri_clr];[sec_clr];[ter_clr]"])||!archivegraphic)
		var/icon/i
		if((istype(src,/NPC)||istype(src,/PC))&&src:subrace&&locate(src:subrace))
			var/obj/o=locate(src:subrace)
			if(o)
				i=new /icon(initial(o.icon))
		else if(initial(icon))
			i=new /icon(initial(icon))
		else
			i=new /icon(icon)
		if(pri_clr!="none"||sec_clr!="none"||ter_clr!="none")
			i=icon(swapcolors(i,pri_clr,sec_clr,ter_clr))
		if(istype(src,/E))
			var/icon/NI=new(i)
			for(var/v in icon_states(icon))
				if(findtext(v,"equip"))
					var/icon/I=icon(i,v)
					I.Flip(NORTH)
					NI.Insert(I,"[v] r",,,1,2)
			i=NI
		if(ismob(src))
			var/icon/NI=new(i)
			for(var/v in icon_states(icon))
				var/icon/I=icon(i,v)
				I.Flip(NORTH)
				NI.Insert(I,"[v] r",,,1,2)
			i=NI
		if(archivegraphic)
			iconlist["[sourcei];[pri_clr];[sec_clr];[ter_clr]"]=i
		else
			icon=i
	if(archivegraphic)
		icon=iconlist["[sourcei];[pri_clr];[sec_clr];[ter_clr]"]
	if(e)
		src:Equip(loc)
	/*if(istype(src,/obj/G))
		if(!isicon(iconlist["[sourcei][icon_state][pri_clr][sec_clr][ter_clr]drag"]))
			var/icon/I=icon('cursor.dmi',"drag")
			var/icon/I2=new(iconlist["[sourcei][pri_clr][sec_clr][ter_clr]"],icon_state)
			I.Blend(I2,ICON_OVERLAY)
			var/icon/i=new('shade.dmi',"50")
			I.Blend(i,ICON_SUBTRACT)
			i=new('cursor.dmi',"drag")
			I.Blend(i,ICON_OVERLAY)
			iconlist["[sourcei][icon_state][pri_clr][sec_clr][ter_clr]drag"]=I
		mouse_drag_pointer=iconlist["[sourcei][icon_state][pri_clr][sec_clr][ter_clr]drag"]*/


mob/LightInitialize()
	var/icon/i=new()
	var/obj/o=locate(subrace)
	sourcei="[initial(o.icon)]"
	if(!iconlist["[sourcei];[pri_clr];[sec_clr]"])
		i=icon((o)?(o.icon):(icon))
		i=swapcolors(i,pri_clr,sec_clr)
		var/icon/NI=new(i)
		for(var/v in list("male","female"))
			var/icon/I=icon(i,v)
			I.Flip(NORTH)
			NI.Insert(I,"[v] r",,,1,2)
		i=NI
		iconlist["[sourcei];[pri_clr];[sec_clr]"]=i
	if(!iconlist["[gender][ter_clr]"])
		i=icon('hair.dmi')
		if(gender=="female"){i=icon('fhair.dmi')}
		i=swapcolors(i,ter_clr)
		iconlist["[gender][ter_clr]"]=i
	Light(lighting,1)

