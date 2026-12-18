map/parent_type=/obj

map
	var/tmp/autojoin=-1 // set to 0 to transition stuff
	proc/Initialize()
		if(!icon) return
		LightInitialize("[initial(icon)]")
		if(!istype(src,/map/building/wall/sidewall))
			SetAutoJoin()
			if(autojoin>=0)
				if(!density){swim["x[x]y[y+1]z[z]l[GetFloor()]"]=null}
				AutoJoin()
		spawn(50) Texture()
	proc/Texture()
		if(texture&&isicon(icon))
			//var/icon/II=icon(icon,icon_state)
			//II.Blend(rgb(0,0,0,255),ICON_MULTIPLY)
			if(!textureincrements["[texture]"])
				if(isicon(texture))
					var/icon/xx=icon(texture)
					textureincrements["[texture]"]=round(xx:Width()/32)
				else
					textureincrements["[texture]"]=3
			var/texinc=textureincrements["[texture]"]
			var/index="[sourcei]"//IconHash(II,"[sourcei];[icon_state]")
			if(!texturelist["[index];[x%texinc];[y%texinc];[texture]"])
				var/icon/I=icon(icon)
				if(isicon(I))
					I.Blend(rgb(0,0,0,255),ICON_MULTIPLY)
					var/icon/i
					if(isicon(texture))
						i = new(texture)
						i.Crop(1+(x%texinc)*32,1+(y%texinc)*32,32+(x%texinc)*32,32+(y%texinc)*32)
					else
						i=icon('bump.dmi',"[texture] [x%texinc],[y%texinc]")
					I.Blend(i,ICON_MULTIPLY)
					texturelist["[index];[x%texinc];[y%texinc];[texture]"]=I
			overlays+=icon(texturelist["[index];[x%texinc];[y%texinc];[texture]"],icon_state)
	proc/AddTransition(direction,is)
		var/atom/tt=get_step(src,direction)
		if(tt.GetFloor()!=GetFloor())
			for(var/map/mm in tt)
				if(mm.GetFloor()==GetFloor())
					if(mm.primarypiece&&mm.layer>layer)
						return
					tt=mm
					break
		if(tt)
			var/image/II//=texturelist["[initial(icon)];[icon_state];[is];[texture];[tt.x%3];[tt.y%3]"]
			var/icon/ii=icon(icon)
			if(texture)
				if(!textureincrements["[texture]"])
					if(isicon(texture))
						var/icon/xx=icon(texture)
						textureincrements["[texture]"]=round(xx:Width()/32)
					else
						textureincrements["[texture]"]=3
				var/texinc=textureincrements["[texture]"]
				var/index="[sourcei]"//IconHash(II,"[sourcei];[icon_state]")
				if(!texturelist["[index];[tt.x%texinc];[tt.y%texinc];[texture]"])
					var/icon/I=icon(icon)
					if(isicon(I))
						I.Blend(rgb(0,0,0,255),ICON_MULTIPLY)
						var/icon/i
						if(isicon(texture))
							i = new(texture)
							i.Crop(1+(tt.x%texinc)*32,1+(tt.y%texinc)*32,32+(tt.x%texinc)*32,32+(tt.y%texinc)*32)
						else
							i=icon('bump.dmi',"[texture] [tt.x%texinc],[tt.y%texinc]")
						I.Blend(i,ICON_MULTIPLY)
						texturelist["[index];[tt.x%texinc];[tt.y%texinc];[texture]"]=I
				ii=icon(icon)
				ii.Blend(texturelist["[index];[tt.x%texinc];[tt.y%texinc];[texture]"],ICON_OVERLAY)
			ii.Blend(icon('turftransitions.dmi',is),ICON_AND)
			II=image(ii,,icon_state,layer,)
			//texturelist["[initial(icon)];[icon_state];[is];[texture];[tt.x%3];[tt.y%3]"]=I
			if(istype(tt,/map/natural/water))
				tt:lightingindex+="[is]@"
			tt.overlays+=II
			del II

	proc/AutoJoin()
		if(autojoin<=0) return
		for(var/vv in list(1,2,4,8))
			var/is=null
			if((autojoin&dirbits[vv])==dirbits[vv] && \
				(autojoin&dirbits[turn(vv,45)])==dirbits[turn(vv,45)] && \
				(autojoin&dirbits[turn(vv,-45)])==dirbits[turn(vv,-45)])
				is="[vv]"
			else if((autojoin&dirbits[vv])==dirbits[vv] && \
				(autojoin&dirbits[turn(vv,45)])!=dirbits[turn(vv,45)])
				is="[vv]corner"
			if(is)
				AddTransition(vv,is)
		for(var/vv in list(5,6,9,10))
			var/is=null
			if((autojoin&dirbits[vv])==dirbits[vv] && \
				(autojoin&dirbits[turn(vv,45)])==dirbits[turn(vv,45)] && \
				(autojoin&dirbits[turn(vv,-45)])==dirbits[turn(vv,-45)])
				is="[vv]"
			if(is)
				AddTransition(vv,is)

	proc/SetAutoJoin()
		if(autojoin<0) return 0
		for(var/vv in list(1,2,4,8,5,6,9,10))
			var/turf/t2=get_step(src,vv)
			if(t2&&t2.GetFloor()==GetFloor()&&(density==t2.density))
				if(initial(t2.icon)!=initial(icon))
					autojoin|=dirbits[vv]
				else if((autojoin&dirbits[vv])==dirbits[vv])
					autojoin&=~dirbits[vv]
					continue
			if(t2)
				for(var/map/m in t2)
					if(m.GetFloor()==GetFloor()&&!istype(m,/map/building/wall/sidewall)&&(density==m.density))
						if(initial(m.icon)!=initial(icon))
							autojoin|=dirbits[vv]
						else if((autojoin&dirbits[vv])==dirbits[vv])
							autojoin&=~dirbits[vv]
							continue


map/building/wall
	cave_wall
		density=1
		layer=2.8
		icon='cave.dmi'
		icon_state="wall"
		texture='rockytexture.dmi'
		pri_clr = "cave"
		sec_clr = "beams"
		top=/map/building/wall/sidewall/cave
map/building/wall/sidewall/cave
	icon = 'cavetop.dmi'
	pri_clr = "cave"
	sec_clr = "beams"

map/natural
	ground
		layer=2.001
		icon='ground.dmi'
		autojoin=0
		cost=2 // Costs more than man-made paths and the like
		grass
			icon='grass.dmi'
			icon_state="grass"
			texture='grasstexture.dmi'
			layer=2.005
		dirt
			icon='dirt.dmi'
			icon_state="dirt"
			layer=2.003
			texture='dirttexture.dmi'
		cave_floor
			icon='cave.dmi'
			icon_state="floor"
			pri_clr = "cave"
			sec_clr = "beams"
			layer= 2.002
			texture='rough.png'
		sand
			icon='sand.dmi'
			icon_state="sand"
			layer=2.0045
			texture='sandtexture.dmi'
		desert
			icon='desert.dmi'
			icon_state="desert"
			layer=2.004
		snow
			icon='snowg.dmi'
			icon_state="snow"
			layer=2.006
		ice
			icon='ice.dmi'
			icon_state="ice"
			autojoin=-1
			reflective=1
			Initialize()
				underlays+=image(icon,,icon_state,layer-0.9)
				icon_state="[icon_state]r"
				..()
		Initialize()
			..()
			var/floor=GetFloor()
			for(var/n in list(1,2,4,8))
				var/turf/t=get_step(src,n)
				if(((stopdirs&n)==n)||density)
					spawn(50)
						if(t)
							SetAccess(turn(n,180),t.x,t.y,z,floor,null)
						SetAccess(n,x,y,z,floor,null)
				else if(isturf(t))
					SetAccess(turn(n,180),t.x,t.y,t.z,floor,src)
	mountain
		density=1
		layer=2.8
		icon='mountain.dmi'
		cliff
			icon_state="cliff"
			texture='rockytexture.dmi'
		snowcliff
			icon='mountainsnow.dmi'
			icon_state="cliff"
			texture='rockytexture.dmi'
	water
		transtype="water"
		totranstype="newwater"
		density=1
		icon='water.dmi'
		icon_state="waterdir"
		pri_clr="blue"
		reflective=1
		mouse_opacity=1
		maskstate="mask"
		primarypiece=1
		layer=2
		proc/GenerateRipples()
			if(disableripples) return 0
			var/icon/composite=icon('shade.dmi',"mask")
			var/icon/list/components[]=list()
			// var/icon/list/
			var/index="[pri_clr]"
			//var/floor=GetFloor()
			for(var/vv in list(0,1,2,4,8,5,6,9,10))
				var/icon/component=icon('shade.dmi',"mask")
				var/turf/TT=get_step(src,vv)
				if(istype(TT,/turf/map))
					if(TT.icon&&abs(TT.layer-layer)<=2) // Change this if...
						var/icon/WIP=icon(TT.icon,TT.icon_state)
						index+=";[initial(TT.icon)]&[TT.icon_state]@[vv];"
						WIP.Blend(rgb(0,0,0),ICON_MULTIPLY)
						component.Blend(WIP,ICON_OVERLAY)
				for(var/map/MM in get_step(src,vv))
					if(MM.invisibility<90&&MM.icon&&abs(MM.layer-layer)<=2&&!istype(MM,/map/natural/water)) // And this one...
						var/icon/WIP=icon(MM.icon,MM.icon_state)
						index+=";[initial(MM.icon)]&[MM.icon_state]@[vv];"
						WIP.Blend(rgb(0,0,0),ICON_MULTIPLY)
						component.Blend(WIP,ICON_OVERLAY)
				components["[vv]"]=component
			// Check the index
			if(!texturelist["Ripple_[index]"])
				// Okay, I have my black components; now build ripples
				var/icon/list/composites[]=list()
				var/icon/PrevWIP=icon('shade.dmi',"mask")
				for(var/nn=1 to 8)
					// Generate primary wave
					var/icon/WIP=icon('shade.dmi',"mask")
					for(var/vv in list(0,1,2,4,8,5,6,9,10))
						if(isicon(components["[vv]"]))
							// There is a corresponding component
							var/icon/Line=icon(components["[vv]"])
							if(vv in list(1,2,4,8))
								Line.Shift(vv,32-nn)
								WIP.Blend(Line,ICON_OVERLAY)
								Line=icon(components["[vv]"])
								Line.Shift(vv,32-nn)
								Line.Shift(turn(vv,90),nn-1)
								WIP.Blend(Line,ICON_OVERLAY)
								Line=icon(components["[vv]"])
								Line.Shift(vv,32-nn)
								Line.Shift(turn(vv,-90),nn-1)
								WIP.Blend(Line,ICON_OVERLAY)
							else if(vv in list(5,6,9,10))
								Line.Shift(turn(vv,45),32-nn)
								Line.Shift(turn(vv,-45),33-nn)
								WIP.Blend(Line,ICON_OVERLAY)
								Line=icon(components["[vv]"])
								Line.Shift(turn(vv,-45),32-nn)
								Line.Shift(turn(vv,45),33-nn)
								WIP.Blend(Line,ICON_OVERLAY)

							else
								for(var/ii in list(5,6,9,10)) // Use diagonals if I want sharp corners
									Line=icon(components["[vv]"])
									Line.Shift(ii,nn-1)
									WIP.Blend(Line,ICON_OVERLAY)
					if(nn>1)
						PrevWIP.Blend(rgb(255,0,0),ICON_AND)
						WIP.Blend(PrevWIP,ICON_OVERLAY)
						WIP.SwapColor(rgb(255,0,0),rgb(0,0,0,0))
					PrevWIP.Blend(WIP,ICON_OVERLAY)
					WIP.SwapColor(rgb(0,0,0),rgb(106,106,106))
					WIP=swapcolors(WIP,pri_clr)
					WIP.Blend(rgb(255,255,255,(170-(20*nn))),ICON_MULTIPLY)

					if(nn<5)
						if(nn>1)
							var/icon/First=composites["1"]
							WIP.Blend(First,ICON_OVERLAY)
						composites["[nn]"]=WIP
					else if(composites["[(nn%5)+1]"])
						var/icon/First=composites["[(nn%5)+1]"]
						WIP.Blend(First,ICON_OVERLAY)
						composite.Insert(WIP,"",2,((nn%5)+1),0,5)
				texturelist["Ripple_[index]"]=composite
			var/image/overlay=image(texturelist["Ripple_[index]"],,"",layer+0.0001)
			overlays+=overlay

		Initialize()
			if("[type]"=="/map/natural/water")
				GenerateRipples()
			if(icon_state=="waterdir")
				icon_state="water[dir]"
			..()
			var/floor=GetFloor()
			for(var/n in list(1,2,4,8))
				var/turf/t=get_step(src,n)
				if(((stopdirs&n)==n)||density)
					spawn(50)
						if(t)
							SetAccess(turn(n,180),t.x,t.y,t.z,floor,null)
						SetAccess(n,x,y,z,floor,null)
				else if(isturf(t)&&(istype(src,/map/natural/water/surface)||istype(src,/map/natural/water/shallow)))
					SetAccess(turn(n,180),t.x,t.y,t.z,floor,src)
		surface
			density=0
			cost=5
			primarypiece=1
			DblClick()
				if(!usr.tmpmisc["fishing"])
					for(var/E/fishing_rod/FR in usr)
						if(FR.equipped)
							FR.MouseDrop(src,FR.loc,loc)
			Initialize()
				// Create some ripples
				GenerateRipples()
				..()



		waterfall
			transtype="revwater"
			totranstype="light"
			reflective=0
			density=0
			layer=5.4
			mouse_opacity=0
			icon='waterfall.dmi'
			icon_state="waterfall"
			pri_clr="light blue"
			top
				icon_state="waterfall top"
		spray
			transtype="revwater"
			//totranstype="revwater"
			density=0
			layer=5.5
			icon='waterfall.dmi'
			icon_state="spray"
			pri_clr="cyan"
		shallow
			density=0
			cost=3
			primarypiece=1
			Initialize()
				// Create some ripples
				GenerateRipples()
				..()
			DblClick()
				for(var/E/fishing_rod/FR in usr)
					if(FR.equipped)
						if(GetFloor()==usr.GetFloor())
							usr.setDir(src)
							if(usr.reflection)
								usr.reflection.dir=usr.dir
							var/obj/fx/lure/FL=new(loc,src:icon,usr)
							usr.tmpmisc["fishing"]=FL
							FL.layer=usr.layer
							flick("plunk",FL)
							FL.invisibility=usr.invisibility
							usr<<"You cast your line."



