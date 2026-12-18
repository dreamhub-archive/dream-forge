map/natural/slope
	icon='ground.dmi'
	autojoin=0
	shadelayer=6
	var/floor1=1
	var/floor2=1
	var/movedir
	layer=2.4
	Initialize()
		..()
		spawn(25)
			for(var/n in list(1,2,4,8))
				SetAccess(n,x,y,z,floor1,null,"fromstairs") // was null
				var/turf/t=get_step(src,n)
				if(t)
					SetAccess(turn(n,180),t.x,t.y,t.z,floor1,null,"fromstairs") // was null
		spawn(300)
			var/list/dirs[]=list(1,2,4,8)
			if(istype(src,/map/natural/slope/west))
				dirs-=4
				dirs+=6
			else if(istype(src,/map/natural/slope/east))
				dirs-=8
				dirs+=10
			for(var/n in dirs)
				var/turf/t=get_step(src,n)
				if(t)
					var/map/natural/slope/o
					for(var/map/natural/slope/mm in t)
						if(mm.floor1==floor1)
							o=mm
							break
					if(o)
						if(n==10) n=8
						else if(n==6) n=4
						SetAccess(turn(n,180),t.x,t.y,z,floor1,src,"stairs")
					else
						var/atom/TT
						for(var/map/mm in t)
							if(!mm.density&&(mm.GetFloor()==floor1||mm.GetFloor()==floor2))
								TT=mm
								break
						if(!TT)
							if(istype(t,/turf/map))
								TT=t
								if(!t.density&&(t.GetFloor()==floor1||t.GetFloor()==floor2))
									TT=t
						if(!(n in list(turn(movedir,90),turn(movedir,-90))))
							if(TT)
								if(n==10) n=8
								else if(n==6) n=4
								SetAccess(turn(n,180),t.x,t.y,z,TT.GetFloor(),src,"stairs")
								SetAccess(n,x,y,z,floor1,TT,"fromstairs")
								stairchanges["f[TT.GetFloor()]x[t.x]y[t.y]z[t.z]d[turn(n,180)]c"]=1
								stairchanges["f[floor1]x[x]y[y]z[z]d[n]cstairs"]=-1
								if(TT.GetFloor()==floor2)
									floorchanges["f[floor1]x[x]y[y]z[z]d[n]c"]=floor2
									floorchanges["f[floor2]x[t.x]y[t.y]z[t.z]d[turn(n,180)]cstairs"]=floor1
									floorchanges["f[floor2]x[t.x]y[t.y]z[t.z]d[turn(n,180)]cstairs"]=floor1
	Coming(mob/O)
		if(ismob(O))
			O:misc["stairs"]=movedir
			if(O.dir!=movedir&&O.dir!=turn(movedir,180))
				if(!(locate(/map/natural/slope) in O.loc))
					return 0
		return O.dir
	Leaving(atom/O)
		if(ismob(O)&&O:misc["stairs"]==movedir)
			if(O:dir!=movedir&&O:dir!=turn(movedir,180))
				if(!locate(/map/natural/slope) in get_step(O,O:dir))
					return 0
			else if(O:dir==movedir&&layer!=(-2+(floor2*6)))
				O:layer=-2+(floor2*6)
				if(!(O.z in exteriors))
					O:see_invisible=floor2
					O:invisibility=floor2
				// [[O:Adjust()
			else if(O:dir==turn(movedir,180)&&layer!=(-2+(floor1*6)))
				O:layer=-2+(floor1*6)
				if(!(O.z in exteriors))
					O:see_invisible=floor1
					O:invisibility=floor1
				// [[O:Adjust()
			if(!locate(/map/natural/slope) in get_step(O,O:dir))
				O:misc["stairs"]=null
		return O.dir
	north
		icon_state="su"
		movedir=1
		grass
			icon='grass.dmi'
			icon_state="grassf"
			texture='grasstexture.dmi'
		snow
			icon='snowg.dmi'
			layer=2.45
			icon_state="snowf"
		dirt
			icon='dirt.dmi'
			layer=2.35
			icon_state="dirtf"
			texture='dirttexture.dmi'
	south
		icon_state="sd"
		movedir=2
		grass
			icon='grass.dmi'
			icon_state="grassb"
			texture='grassbtexture.dmi'
		snow
			icon='snowg.dmi'
			layer=2.45
			icon_state="snowb"
		dirt
			icon='dirt.dmi'
			layer=2.35
			icon_state="dirtb"
			texture='dirttexture.dmi'
	west
		icon_state="sl1"
		movedir=8
		Coming(atom/O)
			if(ismob(O))
				O:misc["stairs"]=movedir
				if(O.dir!=movedir&&O.dir!=turn(movedir,180))
					if(!(locate(/map/natural/slope) in O.loc))
						return 0
				if(O:dir==movedir)
					return 9
			return O.dir
		Leaving(atom/O)
			if(ismob(O)&&O:misc["stairs"]==movedir)
				if(O:dir!=movedir&&O:dir!=turn(movedir,180))
					if(!locate(/map/natural/slope) in get_step(O,O:dir))
						return 0
				else if(O:dir==movedir&&layer!=(-2+(floor2*6)))
					O:layer=-2+(floor2*6)
					if(!(O.z in exteriors))
						O:see_invisible=floor2
						O:invisibility=floor2
					// [[O:Adjust()
				else if(O:dir==turn(movedir,180)&&layer!=(-2+(floor1*6)))
					O:layer=-2+(floor1*6)
					if(!(O.z in exteriors))
						O:see_invisible=floor1
						O:invisibility=floor1
					// [[O:Adjust()
					if(O:dir==turn(movedir,180))
						return 6
				if(!locate(/map/natural/slope) in get_step(O,O:dir))
					O:misc["stairs"]=null
			return O.dir
		grass
			icon='grass.dmi'
			icon_state="grassl"
			texture='grassltexture.dmi'
		snow
			icon='snowg.dmi'
			layer=2.45
			icon_state="snowl"
		dirt
			icon='dirt.dmi'
			layer=2.35
			icon_state="dirtl"
			texture='dirttexture.dmi'
	east
		icon_state="sr1"
		movedir=4
		Coming(atom/O)
			if(ismob(O))
				O:misc["stairs"]=movedir
				if(O.dir!=movedir&&O.dir!=turn(movedir,180))
					if(!(locate(/map/natural/slope) in O.loc))
						return 0
				if(O:dir==movedir)
					return 5
			return O.dir
		Leaving(atom/O)
			if(ismob(O)&&O:misc["stairs"]==movedir)
				if(O:dir!=movedir&&O:dir!=turn(movedir,180))
					if(!locate(/map/natural/slope) in get_step(O,O:dir))
						return 0
				else if(O:dir==movedir&&layer!=(-2+(floor2*6)))
					O:layer=-2+(floor2*6)
					if(!(O.z in exteriors))
						O:see_invisible=floor2
						O:invisibility=floor2
					// [[O:Adjust()
				else if(O:dir==turn(movedir,180)&&layer!=(-2+(floor1*6)))
					O:layer=-2+(floor1*6)
					if(!(O.z in exteriors))
						O:see_invisible=floor1
						O:invisibility=floor1
					// [[O:Adjust()
					if(O:dir==turn(movedir,180))
						return 10
				if(!locate(/map/natural/slope) in get_step(O,O:dir))
					O:misc["stairs"]=null
			return O.dir
		grass
			icon='grass.dmi'
			icon_state="grassr"
			texture='grassrtexture.dmi'
		snow
			icon='snowg.dmi'
			layer=2.45
			icon_state="snowr"
		dirt
			icon='dirt.dmi'
			layer=2.35
			icon_state="dirtr"
			texture='dirttexture.dmi'
