//area/tmp/var{floor;floors}
area/exterior
	name="";mouse_opacity=0;invisibility=1;var/icon/icon2
area/underwater
	layer=20
	icon='water.dmi'
	icon_state="underwater"
	proc/Generate()
		for(var/map/a in contents)
			a.underwater=1
			if(a.layer>4) a.layer-=1.5
		for(var/turf/t in src)
			if(istype(t,/turf/map))
				t.underwater=1
				if(t.layer>4) t.layer-=1.5
		del src
area/watersurface
	layer=2.1
	var/color_
area/underwater/blocked
	icon_state="underwaterb"
	Generate()
		for(var/map/a in contents)
			a.underwater=1
			if(a.layer>4) a.layer-=1.5
		for(var/turf/map/t in src)
			t.underwater=1
			if(t.layer>4) t.layer-=1.5

var/list/overlapobjects[]=list()
var/list/overlaplayers[]=list()
var/list/overlapoccupied[]=list()
var/unusedZ=1

map/generator //at least one of these must be placed on every map
	//these are also used to define the business(es) on that map
	//you should be able to use multiple on a map (for outdoor markets or wherever you
	//need more businesses on one map), just set mainmap to 0
	var/mainmap=1 //**IMPORTANT** This should be set to 0 if this isn't the map's main generator
	var/floors=1 //number of floors the map has
	var/interior=0 //set to 1 for interior maps
	var/business
	var/mob/owner
	var/containers[]=list() //automatic list of containers owned by this establishment
	var/list/treasure[]=list() //highly value--willing to trade more for these items
	var/list/value[]=list() //value average--willing to trade for about the actual worth
	var/list/dislike[]=list() //hardly value--will trade less; this is default for NPCs
	var/list/refuse[]=list() //will refuse to pay for these objects; default for stores
	var/list/power[]=list() //will be used to keep track of each division of power in this map
	var/list/rep[]=list() //reputation list for this map (if it is an establishment)
	var/wealth=0 //cash reserve for establishments
	icon='shade.dmi'
	icon_state="generator"
	lighting=4
	New()
		tag=name
		icon_state="none"
		var/obj/G/gold/c=new(src)
		c.amount=wealth
		wealth=c
		value+=/obj/G/gold
/*	proc/getRep(mob/M)
		return rep["[M.tag]"]
	proc/addRep(mob/M,amnt)
		rep["[M.tag]"]+=amnt
		if(getRep(M)>100)
			rep["[M.tag]"]=100
		else if(getRep(M)<1)
			rep["[M.tag]"]=1*/
	proc/Generate()
		if(!mainmap) return //skip this if this isn't a main map definition
		world.log << "Generating map \"[name]\" from ([z]-[z+floors-1]) to ([unusedZ])."
		var/origz = z
		if(z!=unusedZ)
			z=unusedZ
		unusedZ++
		//adds this map to the exteriors list; this is for simple z-level reference \
		on objs...so we know if they are inside or out by checking if z in exteriors
		if(!interior)
			exteriors+=z
		//here we go through all the turfs on the bottom layer and add exterior area\
		if necessary; then we set the source for each turf/map
		for(var/turf/t in block(locate(1,1,origz),locate(world.maxx,world.maxy,origz)))
			if(istype(t,/turf/map))
				t:sourcei="[initial(t.icon)]"

		// Here's where the moving goes down
		var/n1=origz
		var/n2=origz+(floors-1)
		var/list/nowater=list()
		for(var/turf/t in block(locate(1,1,n1),locate(world.maxx,world.maxy,n2)))
			if(!t.icon&&!t.contents.len) continue
			var/water
			var/pp=0
			var/opp
			var/icon/solidcheck=icon('shade.dmi',"mask")
			var/solidindex=""
			var/noreflect=0
			// Check if this turf is walkable.  There should be a counter check at the end of this
			// in case the turf is actually above everything else
			if(!interior)
				if(istype(t,/turf/map/ground)||istype(t,/turf/map/natural/ground))
					overlaplayers["[t.x],[t.y],[z]"]=t.z-origz+1

			for(var/atom/movable/o in t)
				if(!(o:sourcei))
					o:sourcei="[initial(o.icon)]"
				// Check that this is a walkable area (istype /map/building/floor, /map/natural/, etc
				if(!interior)
					if(!overlaplayers["[t.x],[t.y],[z]"])
						// If we haven't found a walkable space yet, then check this object
						if(istype(o,/map/building/floor)||istype(o,/map/natural))
							overlaplayers["[t.x],[t.y],[z]"]=o.z-origz+1
					else if(istype(o,/map/building))
						// Walkable is set; if this object is above the walkable area, mark it for removal
						if((o.z-origz)+1>overlaplayers["[t.x],[t.y],[z]"])
							if(o:GenerateOverhead())
								if(!overlapobjects["[t.x],[t.y],[z]"])
									overlapobjects["[t.x],[t.y],[z]"]=new /list()
								overlapobjects["[t.x],[t.y],[z]"]+=o
				if(o.z!=z)
					o:layer+=(o:z-origz)*6
					if(interior) o:invisibility+=o:z-origz
					if(ismob(o)&&interior)
						o:see_invisible+=o:z-origz+0.1 // Check this out sometime
					if(istype(o,/map/building/stairs))
						o:floor1+=(o:z-origz)
						o:floor2+=(o:z-origz)
					if(istype(o,/map/natural/slope))
						o:floor1+=(o:z-origz)
						o:floor2+=(o:z-origz)
					o:loc=locate(o:x,o:y,z)
				if(pp<2&&istype(o,/map)&&"[initial(o.icon)]"!="shade.dmi")
					var/icon/I=icon(o.icon,(o.maskstate)?(o.maskstate):(o.icon_state))
					if(o.pixel_y) I.Shift(1,o.pixel_y)
					if(o.pixel_x) I.Shift(4,o.pixel_x)
					if(I)
						solidcheck.Blend(I,ICON_OVERLAY)
					solidindex+="[o.sourcei];[(o.maskstate)?(o.maskstate):(o.icon_state)]:"
					if(!pp&&o:primarypiece>-1)
						pp=1
						opp=o
						o:primarypiece=1
					if(pp==1&&(SolidIcon(solidcheck,solidindex,"mask")))
						pp=2
						if(opp) opp:primarypiece=0
						opp=o
						o:primarypiece=2
				// These exceptions prevent this space from registering as water
				if(istype(o,/map/building/floor)){if(o.dir==1){water="no"}}
				if(istype(o,/map/natural/ground)){if(o.dir==1){water="no"}}
				if(nowater["x[o.x]y[o.y]"]){water="no"}
				// Set up water if necessary
				if(istype(o,/map/natural/water))
					o.name=""
				if(istype(o,/map/natural/water)&&!water)
					if(!istype(o,/map/natural/water/waterfall)&&!istype(o,/map/natural/water/spray))
						if(!o.density)
							water="[istype(o,/map/natural/water/shallow)?"shallow:":""][o:pri_clr]"
						var/area/watersurface/WS=locate("watersurface;[o:pri_clr];[o:layer]")
						if(!WS)
							WS=new()
							WS.tag="watersurface;[o:pri_clr];[o:layer]"
							WS.layer=o:layer
							WS.color=o:pri_clr
						if(WS&&isturf(o:loc))
							WS.contents:Add(o:loc)
				if(istype(o,/map))
					if(istype(o,/map/building/wall))
						// Check out this spawns...
						spawn(30) reflects["x[o.x]y[o.y+1]z[o.z]l[o.GetFloor()]"]=0
						noreflect=1
					if(o:reflective)
						// Check out this spawn...
						spawn(30)
							reflects["x[o.x]y[o.y+1]z[o.z]l[o.GetFloor()]"]=o:reflective
							for(var/map/M in get_step(t,2))
								if(M.GetFloor()==GetFloor()&&!M.reflective)
									reflects["x[o.x]y[o.y]z[o.z]l[o.GetFloor()]"]=o:reflective
									break
							for(var/map/M in get_step(t,6))
								if(M.GetFloor()==GetFloor()&&!M.reflective)
									reflects["x[o.x+1]y[o.y]z[o.z]l[o.GetFloor()]"]=o:reflective
									break
							for(var/map/M in get_step(t,10))
								if(M.GetFloor()==GetFloor()&&!M.reflective)
									reflects["x[o.x-1]y[o.y]z[o.z]l[o.GetFloor()]"]=o:reflective
									break
							if(!noreflect)
								for(var/map/M in get_step(t,1))
									if(M.GetFloor()==GetFloor()&&!M.reflective)
										reflects["x[o.x]y[o.y+2]z[o.z]l[o.GetFloor()]"]=o:reflective
										break
					//if(!istype(o,/map/building/wall/sidewall))
					//	// Check this for multiple objects in space.
					//	o:SetAutoJoin()
					//	if(o:autojoin>=0){nowater["x[o.x]y[o.y+1]"]=1}
			var/turf/map/T=t
			if(istype(t,/turf/map))
				t:sourcei="[initial(t.icon)]"
				if(t.z!=z)
					T=new t.type(locate(t.x,t.y,z))
					if(T:autojoin != t.autojoin)
						T:autojoin=t.autojoin
					if(T:underwater != t:underwater)
						T:underwater=t:underwater
					if(T:underwater != t:underwater)
						T:icon=t:icon
					if(T:icon_state != t:icon_state)
						T:icon_state=t:icon_state
					if(T:density != t:density)
						T:density=t:density
					if(T:opacity != t:opacity)
						T:opacity=t:opacity
					if(T:sourcei != "[initial(t.icon)]")
						T:sourcei="[initial(t.icon)]"
					if(T:layer != t.layer+((t:z-origz)*6))
						T:layer=t.layer+((t:z-origz)*6)
					if(istype(t,/turf/map/ground)){if(t.dir==1){water="no"}}
					if(interior) T:invisibility+=(t:z-origz)

					//T:SetAutoJoin() // This may need to change
					//if(T:autojoin>=0) nowater["x[T.x]y[T.y+1]"]=1
					if(istype(t,/turf/map))
						del t
				//else
				//	t.sourcei="[initial(t.icon)]"
					// t.SetAutoJoin()?
				if(pp<2)
					var/icon/I=icon(T.icon,(T.maskstate)?(T.maskstate):(T.icon_state))
					if(T.pixel_y) I.Shift(1,T.pixel_y)
					if(T.pixel_x) I.Shift(4,T.pixel_x)
					solidcheck.Blend(I,ICON_OVERLAY)
					solidindex+="[T.sourcei];[(T.maskstate)?(T.maskstate):(T.icon_state)]:"
					if(!pp&&T.primarypiece>-1)
						pp=1
						opp=T
						T.primarypiece=1
					if(pp==1&&(SolidIcon(solidcheck,solidindex,"mask")))
						pp=2
						if(opp) opp:primarypiece=0
						opp=T
						T.primarypiece=2
			if(water&&water!="no"){swim["x[T.x]y[T.y]z[z]l[1+(T.z-origz)]"]=water}
			if(!istype(t,/turf/map))
				if(t&&!t.contents)
					del t

		spawn(10){if(owner){owner=locate("[owner]")}}//this is for maps that are \
		"owned" by NPCs...this may need changing once player owned buildings are in
		spawn()
			if(interior){while(initializing){sleep(10)}spawn(50){LightMap(z,lighting)}}
var/list/MapChange[]=list()
map/building/exit_marker
	density=1
	icon='shade.dmi'
	icon_state="exit"
	layer=4
	var/ref
	sec_clr="none"
	New()
		if(icon_state=="exit")
			icon_state="none"
		ref=name
		name=""
	Initialize()
		..()
		spawn(40)
			var/map/building/entrance_marker/m=locate("[ref]")
			if(m)
				for(var/v in list(1,2,4,8))
					//accessibleTurfs["[v];[z]"]["f[GetFloor()]x[x]y[y]z[z]d"]=accessibleTurfs["[v];[m.z]"]["f[m.GetFloor()]x[m.x]y[m.y]z[m.z]d"]
					//if(accessibleTurfs"[v];[z]"]["f[GetFloor()]x[x]y[y]z[z]d"]
					//accessibleTurfs["[v];[z]"]["f[GetFloor()]x[x]y[y]z[z]d"]=accessibleTurfs["[v];[m.z]"]["f[m.GetFloor()]x[m.x]y[m.y]z[m.z]d"]
					var/turf/t=get_step(src,turn(v,180))
					if(t)//&&accessibleTurfs["[v];[z]"]["f[GetFloor()]x[t.x]y[t.y]z[z]d"])
						//SetAccess(v,t.x,t.y,z,GetFloor(),m)
						MapChange["[v];[t.x];[t.y];[t.z];[GetFloor()]"]=m
						floorchanges["f[GetFloor()]x[t.x]y[t.y]z[t.z]d[v]c"]=m.GetFloor()
				if(!offsetx["[z]:[m.z]"])
					offsetx["[z]:[m.z]"]=m.x-x
					offsety["[z]:[m.z]"]=m.y-y
				if(!m.z in linkedmaps["[z]"])
					linkedmaps["[z]"]+=m.z
				/*for(var/v in linkedmaps["[m.z]"])
					if(!offsetx["[z]:[v]"])
						offsetx["[*/
	Bumped(mob/M)
		var/map/building/entrance_marker/m=locate("[ref]")
		if(ismob(M)&&m)
			var/turf/t=locate(m.x,m.y,m.z)
			M:loc=t
			M:dir=m.dir
			M:layer=m.layer
			M:invisibility=m.invisibility
			M:see_invisible=M:invisibility+0.1 // What's with the 0.1?
			M:SetMap()

map/building/exit_marker/click_exit
	layer=2.1
	mouse_opacity=1
	invisibility=0
	icon_state="exitc"
	density=0
	Click()
		if(get_dist(src,usr)<=1&&abs(layer-usr.layer)<2)
			density=1
			usr.Move(loc)
			density=0

map/building/entrance_marker
	icon='shade.dmi'
	icon_state="enter"
	layer=4
	New()
		tag="[name]"
		if(icon_state=="enter")
			icon_state="none"
map/room
	var/renting
	var/building
	var/kind="room"
	var/worth=20
	New()
		sleep(5)
		if(building)
			building=locate(building)
			if(!building) del src
			if(!building:rep["_rooms"]){building:rep["_rooms"]=new /list}
			building:rep["_rooms"]+=src
			tag="[building] [name]"
		else
			tag=name
map/start
	icon='shade.dmi'
	icon_state="start"
	layer=4
	invisibility=1
	New()
		icon_state="none"
area
	Entered(mob/M){if(ismob(M)) M:area=src}
proc/Locate(x,y,map)
	var/obj/o=locate("[map]")
	if(o){return locate(x,y,o:z)}


