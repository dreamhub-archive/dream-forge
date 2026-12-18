map
	mouse_opacity=0

//var/list/MOBF[]=list()
var/list/textureincrements[]=list()
turf
	mouse_opacity=0
	icon='shade.dmi'
	icon_state="turfdefault"
	var/tmp/cost=0
	var/tmp/texture
	var/tmp/autojoin=-1
	var/tmp/slope=0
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



turf/map
	var/icon/backupicon
	proc/Initialize()
		..()
		if(!sourcei) return
		if(autojoin>=0)
			//if(!density){swim["x[x]y[y+1]z[z]l[GetFloor()]"]=null}
			SetAutoJoin()
			AutoJoin()
		spawn(50) Texture()
		var/floor=GetFloor()
		for(var/n in list(1,2,4,8))
			var/turf/t=get_step(src,n)
			if(((stopdirs&n)==n)||density)
				if(t)
					SetAccess(turn(n,180),t.x,t.y,t.z,floor,null)
				SetAccess(n,x,y,z,floor,null)
			else if(t)
				SetAccess(turn(n,180),t.x,t.y,t.z,floor,src)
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



	ground
		layer=2.01
	natural
		ground
			layer=2.001
			autojoin=0
			grass
				icon='grass.dmi'
				icon_state="grass"
				texture='grasstexture.dmi'
				layer=2.005
			dry_grass
				icon='grass.dmi'
				icon_state="drygrass"
				texture='grasstexture.dmi'
				layer=2.0045
			dirt
				icon='dirt.dmi'
				icon_state="dirt"
				layer=2.003
				texture='dirttexture.dmi'
			gravel
				icon='dirt.dmi'
				icon_state="gravel"
				layer=2.0035
				texture='dirttexture.dmi'
			cave_floor
				icon='cave.dmi'
				icon_state="floor"
				layer= 2.002
				texture='rough.png'
			snow
				icon='snowg.dmi'
				icon_state="snow"
				layer=2.006
				texture='rough.png'
			desert
				icon='desert.dmi'
				icon_state="desert"
				texture='rough.png'
				layer=2.004
			sand
				icon='sand.dmi'
				icon_state="sand"
				layer=2.0045
				texture='sandtexture.dmi'
			ice
				icon='ice.dmi'
				icon_state="ice"
				texture='rough.png'
				autojoin=-1

	wall
		//infront=1
		density=1
map/building
	var/icon/backupicon
	proc/GenerateOverhead()
		if(icon&&invisibility<90)
			if(!iconlist["[sourcei];[icon_state];overhead"])
				var/icon/WorkingIcon=icon(icon,icon_state)
				WorkingIcon.Blend(rgb(0,0,0,85),ICON_SUBTRACT)
				iconlist["[sourcei];[icon_state];overhead"]=WorkingIcon
				// Need to use a list to track locations
				// Track active locations (based on player presence)
				// Be sure to deal with logout
			backupicon=icon
			return 1
		else
			return 0
	proc/AlterOverhead()
		var/vv=4-length("[overlapoccupied["[x],[y],[z]"]]")
		if(length(underlays)!=vv)
			// Only bother if this is not the current length of underlays
			if(overlapoccupied["[x],[y],[z]"])
				icon=null
				underlays=null
				for(var/xx=1 to min(2,vv))
					// overlays contains texture, so we're using underlays for this
					// this will lead to a disproportionate amount of texture on the transparencies
					var/image/II=image(iconlist["[sourcei];[icon_state];overhead"],,icon_state,layer,)
					underlays+=II
			else
				icon=backupicon
				underlays=null
				Light(lighting,0,null,1)

map/building/sign
	name="sign"
	mouse_opacity=1
	Click(){if(get_dist(src,usr)==1){usr<<"[desc]"}}
map/building/roof{name="roof"}
map/building/floor
	Initialize()
		..()
		var/floor=GetFloor()
		if(reflective)
			underlays+=image(icon,,icon_state,layer-0.9)
			icon_state="[icon_state]r"
		for(var/n in list(1,2,4,8))
			var/turf/t=get_step(src,n)
			if(((stopdirs&n)==n)||density)
				if(t)
					SetAccess(turn(n,180),t.x,t.y,t.z,floor,null)
				SetAccess(n,x,y,z,floor,null)
			else if(t)
				SetAccess(turn(n,180),t.x,t.y,t.z,floor,src)
		Light()
		..()
		//overlays=null
		//if(texture)
		//	Texture()
		//overlays+=image(icon,,"[icon_state]r",layer+0.9)

	name="floor"
	layer=2.01
	temp
		icon='shade.dmi'
		icon_state="tmp"
		Initialize()
			..()
			var/floor=GetFloor()
			var/turf/FT=locate(x,y,z)
			//var/PF/Fake_Turf/FT=new(loc,x,y,z,floor,cost)

			for(var/n in list(1,2,4,8))
				var/turf/t=get_step(src,n)
				if(((stopdirs&n)==n)||density)
					if(t)
						SetAccess(turn(n,180),t.x,t.y,t.z,floor,null)
					SetAccess(n,x,y,z,floor,null,)
				else if(t)
					SetAccess(turn(n,180),t.x,t.y,t.z,floor,FT)
			del src

map/Leaving(atom/O,dd=0)
	if(ismob(O)&&O:misc["stairs"])
		return 1
	if(!dd) dd=O.dir
	if(ismob(O)&&(initial(stopdirs)&dd)==dd) //
		return 0
	return 1
map/Coming(atom/O,dd=0)
	if(ismob(O)&&O:misc["stairs"])
		return 1
	if(!dd) dd=get_dir(O,src)
	if(!dd) dd=O.dir
	if(ismob(O)&&(initial(stopdirs)&(turn(dd,180)))==(turn(dd,180))) //
		return 0
	return 1


map/unlight
	var/intensity=3
	var/increment=0
	icon='shade.dmi'
	icon_state="unlight"
	invisibility=100
	Initialize()
		..()
		spawn(50)
			DarkCircle(src,intensity,increment)
			del src


map/building/stairs_enter
	density=0
	layer=4
	icon='shade.dmi'
	icon_state="stairs"
	New()
		icon_state="none"
		// Check old files if problems arise; there was more, presumably dated stuff here.



	Leaving(atom/O)
		if(ismob(O)&&GetFloor()==O:GetFloor())

			var/stairs=0
			var/turf/t=get_step(src,O:dir)
			var/obj/exit
			// Try reducing this if after testing.
			//if(accessibleTurfs["[O:dir];[z];[GetFloor()];[y%50]"]&&accessibleTurfs["[O:dir];[z];[GetFloor()];[y%50]"]["x[x]y[y]"])
			exit=GetAccess(O:dir,x,y,z,GetFloor())//accessibleTurfs["[O:dir];[z];[GetFloor()];[y%50]"]["x[x]y[y]"]
			if(isobj(exit)&&exit.loc!=t)
				t=exit.loc
			for(var/map/building/stairs/o in t)
				if(o)
					if((o:floor1==GetFloor()&&o.movedir==get_dir(src,o))||o.z!=z)
						O:misc["stairs"]=o:movedir
						stairs=1
					else if((o:floor2==GetFloor()&&o.movedir==get_dir(o,src))||o.z!=z)
						O:misc["stairs"]=o:movedir
						stairs=1
			if(!stairs)
				O:misc["stairs"]=0
		return 1
	Coming(atom/O,d)
		//if(ismob(O))
			//var/s=O:misc["stairs"]
			//O:misc["stairs"]=0
			// Stair bug was slain here.
		return 1

map/building/stairs
	var/floor1=1
	var/floor2=1
	var/movedir
	shadelayer=6
	name="stairs"
	cost=1.5
	layer=2.9
	north
		icon_state="su"
		movedir=1
		Initialize()
			..()
			spawn(25)
				for(var/n in list(1,2,8,4))
					SetAccess(n,x,y,z,floor1,null,"fromstairs")
					var/turf/t=get_step(src,n)
					if(t)
						SetAccess(turn(n,180),t.x,t.y,t.z,floor1,null,"fromstairs")
			spawn(300)
				for(var/n in list(1,2,4,8))
					var/turf/t=get_step(src,n)
					if(t)
						var/map/building/stairs/north/o=locate(/map/building/stairs/north) in t
						var/map/building/stairs_enter/e=locate(/map/building/stairs_enter) in t
						if(o&&o.floor1!=floor1)
							o=null
						if(e&&floor1!=e.GetFloor()&&floor2!=e.GetFloor())
							e=null
						if(o)
							SetAccess(turn(n,180),t.x,t.y,t.z,floor1,src,"stairs")
						if(e)
							if(e.GetFloor()==floor1||e.GetFloor()==floor2)
								SetAccess(turn(n,180),t.x,t.y,z,e.GetFloor(),src,"stairs")
								SetAccess(n,x,y,z,floor1,e,"fromstairs")
								stairchanges["f[e.GetFloor()]x[t.x]y[t.y]z[t.z]d[turn(n,180)]c"]=1
								stairchanges["f[floor1]x[x]y[y]z[z]d[n]cstairs"]=-1
								if(e.GetFloor()==floor2)
									floorchanges["f[floor1]x[x]y[y]z[z]d[n]c"]=floor2
									floorchanges["f[floor2]x[t.x]y[t.y]z[t.z]d[turn(n,180)]cstairs"]=floor1
						continue
		Leaving(atom/O)
			if(ismob(O)&&O:misc["stairs"]==movedir)
				if(O:dir!=1&&O:dir!=2)
					if(!locate(/map/building/stairs/north) in get_step(O,O:dir))
						return 0
				else if(O:dir==1&&layer!=(-2+(floor2*6)))
					O:layer=-2+(floor2*6)
					if(!(O.z in exteriors))
						O:see_invisible=floor2
						O:invisibility=floor2
					// [[O:Adjust()
				else if(O:dir==2&&layer!=(-2+(floor1*6)))
					O:layer=-2+(floor1*6)
					if(!(O.z in exteriors))
						O:see_invisible=floor1
						O:invisibility=floor1
					// [[O:Adjust()
			return 1
		Coming(O)
			if(ismob(O)&&O:misc["stairs"]!=movedir)
				return 0
			return 1
	south
		icon_state="sd"
		movedir=2
		Initialize()
			..()
			spawn(25)
				for(var/n in list(1,2,8,4))
					SetAccess(n,x,y,z,floor1,null,"fromstairs")
					var/turf/t=get_step(src,n)
					if(t)
						SetAccess(turn(n,180),t.x,t.y,z,floor1,null,"fromstairs")
			spawn(300)
				for(var/n in list(1,2,4,8))
					var/turf/t=get_step(src,n)
					if(t)
						var/map/building/stairs/east/o=locate(/map/building/stairs/south) in t
						var/map/building/stairs_enter/e=locate(/map/building/stairs_enter) in t
						if(o&&o.floor1!=floor1)
							o=null
						if(e&&floor1!=e.GetFloor()&&floor2!=e.GetFloor())
							e=null
						if(o)
							SetAccess(turn(n,180),t.x,t.y,t.z,floor1,src,"stairs")
						if(e)
							if(e.GetFloor()==floor1||e.GetFloor()==floor2)
								SetAccess(turn(n,180),t.x,t.y,z,e.GetFloor(),src,"stairs")
								SetAccess(n,x,y,z,floor1,e,"fromstairs")
								stairchanges["f[e.GetFloor()]x[t.x]y[t.y]z[t.z]d[turn(n,180)]c"]=1
								stairchanges["f[floor1]x[x]y[y]z[z]d[n]cstairs"]=-1
								if(e.GetFloor()==floor2)
									floorchanges["f[floor1]x[x]y[y]z[z]d[2]c"]=floor2
									floorchanges["f[floor2]x[t.x]y[t.y]z[t.z]d[1]cstairs"]=floor1
						continue
		Leaving(atom/O)
			if(ismob(O)&&O:misc["stairs"]==movedir)
				if(O:dir!=1&&O:dir!=2)
					if(!locate(/map/building/stairs/south) in get_step(O,O:dir))
						return 0
				else if(O:dir==2&&layer!=(-2+(floor2*6)))
					O:layer=-2+(floor2*6)
					if(!(O.z in exteriors))
						O:see_invisible=floor2
						O:invisibility=floor2
					// [[O:Adjust()
				else if(O:dir==1&&layer!=(-2+(floor1*6)))
					O:layer=-2+(floor1*6)
					if(!(O.z in exteriors))
						O:see_invisible=floor1
						O:invisibility=floor1
					// [[O:Adjust()
			return 1
		Coming(O)
			if(ismob(O)&&O:misc["stairs"]!=movedir)
				return 0
			return 1
	west
		icon_state="sl1"
		movedir=8
		Initialize()
			..()
			spawn(25)
				for(var/n in list(1,2,8,4))
					SetAccess(n,x,y,z,floor1,null,"fromstairs")
					var/turf/t=get_step(src,n)
					SetAccess(turn(n,180),t.x,t.y,z,floor1,null,"fromstairs")
			if(icon_state=="sl2"||icon_state=="sl")
				spawn(300)
					for(var/n in list(1,2,8,6))
						var/turf/t=get_step(src,n)
						if(t)
							var/map/building/stairs/west/o=locate(/map/building/stairs/west) in t
							var/map/building/stairs_enter/e=locate(/map/building/stairs_enter) in t
							if(o&&o.floor1!=floor1)
								o=null
							if(e&&floor1!=e.GetFloor()&&floor2!=e.GetFloor())
								e=null
							if(n==1||n==2)
								if(o&&o:icon_state!="sl1")
									SetAccess(turn(n,180),t.x,t.y,z,floor1,src,"stairs")
								if(e)
									SetAccess(turn(n,180),t.x,t.y,z,floor1,src,"stairs")
									SetAccess(n,x,y,z,floor1,e,"fromstairs")
									stairchanges["f[e.GetFloor()]x[t.x]y[t.y]z[t.z]d[turn(n,180)]c"]=1
									stairchanges["f[floor1]x[x]y[y]z[z]d[n]cstairs"]=-1
								continue
							if(n==8&&e)
								SetAccess(4,t.x,t.y,z,floor2,src,"stairs")
								SetAccess(8,x,y,z,floor1,e,"fromstairs")
								stairchanges["f[floor2]x[t.x]y[t.y]z[t.z]d[4]c"]=1
								stairchanges["f[floor1]x[x]y[y]z[z]d[8]cstairs"]=-1
								floorchanges["f[floor1]x[x]y[y]z[z]d[8]c"]=floor2
								floorchanges["f[floor2]x[t.x]y[t.y]z[t.z]d[4]cstairs"]=floor1
							if(n==6&&o)
								SetAccess(8,t.x,t.y,z,floor1,src,"stairs")
								SetAccess(4,x,y,z,floor1,o,"stairs")
							else if(n==6&&e)
								SetAccess(8,t.x,t.y,z,floor1,src,"stairs")
								SetAccess(4,x,y,z,floor1,e,"fromstairs")
								stairchanges["f[floor1]x[t.x]y[t.y]z[t.z]d[8]c"]=1
								stairchanges["f[floor1]x[x]y[y]z[z]d[4]cstairs"]=-1

		Coming(O)
			if(ismob(O)&&O:misc["stairs"]==movedir)
				if((icon_state=="sl1"||icon_state=="sl")&&O:dir==8)
					return 2
				else if(icon_state=="sl1")
					return 0
				return 1
			else if(ismob(O)&&O:GetFloor()==floor2&&floor2!=floor1)
				return 4
			if(density)//so pathing can work
				return 0
		Leaving(atom/O)
			if(ismob(O)&&O:misc["stairs"]==movedir)
				if(O:dir==8)
					if(O:layer+2==(floor1*6))
						O:layer+=((floor2-floor1)*6)
						if(!(O.z in exteriors))
							O:see_invisible+=(floor2-floor1)
							O:invisibility=O:see_invisible // was +=(floor2-floor1)
						// [[if(ismob(O)){O:Adjust()}
					return 1
				else if(O:dir==4)
					if(O:layer+2==(floor2*6))
						O:layer-=((floor2-floor1)*6)
						if(!(O.z in exteriors))
							O:see_invisible-=(floor2-floor1)
							O:invisibility=O:see_invisible
						// [[if(ismob(O)){O:Adjust()}
					if(icon_state=="sl2"||icon_state=="sl")
						return 3
					return 1
				else if(O:dir==2&&icon_state!="sl1")
					return 1
				else if(O:dir==1&&icon_state!="sl2")
					return 1
			else if(ismob(O)&&O:GetFloor()==floor2&&floor2!=floor1)
				return 4
			if(density) //so pathing can work
				return 0
	east
		icon_state="sr1"
		movedir=4
		Initialize()
			..()
			spawn(25)
				for(var/n in list(1,2,8,4))
					SetAccess(n,x,y,z,floor1,null,"fromstairs")
					var/turf/t=get_step(src,n)
					SetAccess(turn(n,180),t.x,t.y,z,floor1,null,"fromstairs")
			if(icon_state=="sr2"||icon_state=="sr")
				spawn(300)
					for(var/n in list(1,2,10,4))
						var/turf/t=get_step(src,n)
						if(t)
							var/map/building/stairs/east/o=locate(/map/building/stairs/east) in t
							var/map/building/stairs_enter/e=locate(/map/building/stairs_enter) in t
							if(o&&o.floor1!=floor1)
								o=null
							if(e&&floor1!=e.GetFloor()&&floor2!=e.GetFloor())
								e=null
							if(n==1||n==2)
								if(o&&o:icon_state!="sr1")
									SetAccess(turn(n,180),t.x,t.y,z,floor1,src,"stairs")
								if(e)
									SetAccess(turn(n,180),t.x,t.y,z,floor1,src,"stairs")
									SetAccess(n,x,y,z,floor1,e,"fromstairs")
									stairchanges["f[e.GetFloor()]x[t.x]y[t.y]z[t.z]d[turn(n,180)]c"]=1
									stairchanges["f[floor1]x[x]y[y]z[z]d[n]cstairs"]=-1
								continue
							if(n==4&&e)
								SetAccess(8,t.x,t.y,z,floor2,src,"stairs")
								SetAccess(4,x,y,z,floor1,e,"fromstairs")
								stairchanges["f[floor2]x[t.x]y[t.y]z[t.z]d[8]c"]=1
								stairchanges["f[floor1]x[x]y[y]z[z]d[4]cstairs"]=-1
								floorchanges["f[floor1]x[x]y[y]z[z]d[4]c"]=floor2
								floorchanges["f[floor2]x[t.x]y[t.y]z[t.z]d[8]cstairs"]=floor1
							if(n==10&&o)
								SetAccess(4,t.x,t.y,z,floor1,src,"stairs")
								SetAccess(8,x,y,z,floor1,o,"stairs")
							else if(n==10&&e)
								SetAccess(4,t.x,t.y,z,floor1,src,"stairs")
								SetAccess(8,x,y,z,floor1,e,"fromstairs")
								stairchanges["f[floor1]x[t.x]y[t.y]z[t.z]d[4]c"]=1
								stairchanges["f[floor1]x[x]y[y]z[z]d[8]cstairs"]=-1
		Coming(O)
			if(ismob(O)&&O:misc["stairs"]==movedir)
				if((icon_state=="sr1"||icon_state=="sr")&&O:dir==4)
					return 2
				else if(icon_state=="sr1")
					return 0
				return 1
			else if(ismob(O)&&O:GetFloor()==floor2&&floor2!=floor1)
				return 4
			if(density) //so pathing can work
				return 0
		Leaving(atom/O)
			if(ismob(O)&&O:misc["stairs"]==movedir)
				if(O:dir==4)
					if(O:layer+2==(floor1*6))
						O:layer+=((floor2-floor1)*6)
						if(!(O.z in exteriors))
							O:see_invisible+=(floor2-floor1)
							O:invisibility=O:see_invisible
						// [[O:Adjust()
					return 1
				else if(O:dir==8)
					if(O:layer+2==(floor2*6))
						O:layer-=((floor2-floor1)*6)
						if(!(O.z in exteriors))
							O:see_invisible-=(floor2-floor1)
							O:invisibility=O:see_invisible
						// [[O:Adjust()
					if(icon_state=="sr2"||icon_state=="sr")
						return 3
					return 1
				else if(O:dir==2&&icon_state!="sr1")
					return 1
				else if(O:dir==1&&icon_state!="sr2")
					return 1
			else if(ismob(O)&&O:GetFloor()==floor2&&floor2!=floor1)
				return 4
			if(density) //so pathing can work
				return 0
map/building/block
	icon='shade.dmi'
	icon_state="block"
	name=""
	mouse_opacity=0
	density=1
	layer=4.5
	invisibility=51
	Initialize()
		..()
		spawn(50)
			var/floor=GetFloor()
			for(var/n in list(1,2,4,8))
				var/turf/t=get_step(src,n)
				if(t)
					SetAccess(turn(n,180),t.x,t.y,t.z,floor,null)
	Bumped(O)
		if(ismob(O)&&O:misc["stairs"])
			var/obj/o1=locate(/map/building/stairs) in loc
			var/obj/o2=locate(/map/building/stairs) in O:loc
			var/obj/o3=locate(/map/building/stairs_enter) in O:loc
			if(o1&&o2&&o1:GetFloor()==GetFloor()&&o2:GetFloor()==GetFloor()) //Might need to check this
				density=0
				O:Move(loc)
				density=1
			else if(o3&&o3:layer==O:layer)
				density=0
				O:Move(loc)
				density=1
map/building/vblock
	icon='shade.dmi'
	icon_state="vblock"
	layer=4.5
	name=""
	mouse_opacity=0
	New()
		icon_state=""
map/building/oblock
	icon='shade.dmi'
	icon_state="oblock"
	mouse_opacity=0
	opacity=1
	layer=4.5
	name=""
	New()
		icon_state="none"
map/building/accessory
	name=""
	//New()
	//	LightInitialize()
	lines
		icon='shade.dmi'
		l{icon_state="l"}
		r{icon_state="r"}
		u{icon_state="u"}
		d{icon_state="d"}
		half50{layer=5.5;icon_state="50half"}


