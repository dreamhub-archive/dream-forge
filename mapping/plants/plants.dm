var/global/basetreegrids[]=list()
var/global/footmasks[]=list()
var/global/footmaskicons[]=list()
atom/var/stopdirs=0
obj/plant
	var/tmp/thickness=20
	var/tmp/rendered=0
	var/tmp/talloffset=2
	New(L,i=1)
		..()
		while(initializing){sleep(10)}
		//LightInitialize("[initial(icon)]")

		spawn(1)
			Render()
		spawn(100)
			var/floor=GetFloor()
			for(var/n in list(1,2,4,8))
				if(((stopdirs&n)==n)||density)
					var/turf/t=get_step(src,n)
					if(t)
						SetAccess(turn(n,180),t.x,t.y,t.z,floor,null)
					SetAccess(n,x,y,z,floor,null)
	proc/Render()


	//infront=1
	icon='plants.dmi'
	Leaving(atom/O,dd=0)
		if(!dd) dd=O.dir
		if(ismob(O)&&(stopdirs&dd)==dd)
			return 0
		return 1
	Coming(atom/O,dd=0)
		if(!dd) dd=get_dir(O,src)
		if(!dd) dd=O.dir
		if(ismob(O)&&(stopdirs&turn(dd,180))==turn(dd,180)){return 0}return 1
	// eliminate leaflevel and thinner


	flower
		var/autojoin=1
		var/xrange=6
		var/yrange=6
		var/types=3
		var/tall
		layer=2.9 // Below furniture layer

		Render()
			rendered=1
			overlays=null
			underlays=null
			var/minx=-xrange
			var/maxx=xrange
			var/miny=-yrange
			var/maxy=yrange
			var/count=thickness
			if(tall)
				footmasks["[x],[y],[z],[GetFloor()]"]="[initial(icon)];[tall]"
				footmaskicons["[x],[y],[z],[GetFloor()]"]=icon('shade.dmi',tall)
				for(var/obj/plant/PP in loc)
					if(PP==src) continue
					if((!istype(PP,/obj/plant/flower)||!PP:tall)&&PP.GetFloor()==GetFloor())
						if(!iconlist["[initial(PP.icon)];[PP.type];[tall]"])
							var/icon/WIP=icon(PP.icon)
							var/icon/chopper=icon('shade.dmi',"[tall]2")
							chopper.Shift(1,PP.talloffset)
							WIP.Blend(chopper,ICON_ADD)
							iconlist["[initial(PP.icon)];[PP.type];[tall]"]=WIP
						PP.icon=iconlist["[initial(PP.icon)];[PP.type];[tall]"]
						if(PP.rendered)
							// Re-render
							PP.Render()
			if(autojoin)
				if(locate(type) in get_step(src,NORTH))
					maxy=16
				if(locate(type) in get_step(src,EAST))
					maxx=16
				if(locate(type) in get_step(src,SOUTH))
					miny=-16
				if(locate(type) in get_step(src,WEST))
					minx=-16
			count*=((maxx-minx)*(maxy-miny))/(xrange*yrange*4)
			for(var/ii = 0 to count)
				var/icon/II=new(icon)
				var/leaftype=rand(0,types-1)
				var/is="[leaftype]"
				var/image/im=image(II,,is,layer+(((world.maxy-y)*0.0002)),)
				im.pixel_y=rand(miny,maxy)
				im.pixel_x=rand(minx,maxx)
				im.layer+=0.0001*(-12-im.pixel_y) // This way, items in the first row or two will be above tree trunks.
				overlays+=im
			//world.log<<"fdsa;[layer]+([world.maxy]-[y])*0.0005+0.0001*(-12)"
			if(!(z in exteriors))
				invisibility = GetFloor()

		Water_Lace
			name="waterlace"
			icon='waterlilies.dmi'
			icon_state="base"
			types=10
			xrange=10
			yrange=12
			thickness=14
			products=list(/obj/G/raw/ingredient/plant/waterlace_petals, /obj/G/raw/ingredient/plant/waterlace_pad,
							/obj/G/raw/ingredient/plant/waterlace_root)
		Crimson_Down
			name = "crimson down"
			icon='crimsondown.dmi'
			icon_state="base"
			xrange=12
			yrange=12
			thickness=10
			types=3
			products=list(/obj/G/raw/ingredient/plant/crimson_down_petals)
		Eller_Grass
			name = "eller grass"
			icon='ellergrass.dmi'
			icon_state="0"
			types=4
			xrange=7
			yrange=14
			thickness=6
			tall="tallgrass"
		Spindle_Grass
			name = "spindle grass"
			icon='spindlegrass.dmi'
			icon_state="0"
			types=4
			xrange=9
			yrange=14
			thickness=6
			tall="tallgrass"

	vine
		var/types=2
		var/autojoin=1
		icon='vine.dmi'
		icon_state="0,0"
		layer=5.6
		Render()
			rendered=1
			var/atom/Base
			for(var/atom/M in loc)
				if(M.GetFloor()==GetFloor()&&M.icon)
					if(istype(M,/map/building/wall))
						Base=M
						break
					else if(istype(M,/turf/map/wall))
						Base=M
						break
					else if(istype(M,/map/building)||istype(M,/turf/map))
						Base=M
			var/leaftype=rand(0,types-1)
			var/aj=0
			for(var/dd in list(1,2,4,8))
				if((autojoin&dd)==dd)
					if(!(locate(type) in get_step(src,dd)))
						aj|=dd
			icon_state="[leaftype],[aj]"
			if(Base&&Base.icon)
				if(!iconlist["[initial(icon)];[icon_state];[IconHash(icon(Base.icon,Base.icon_state))]"])
					var/icon/II=new(icon,icon_state)
					var/icon/I=icon(Base.icon,Base.icon_state)
					if(isicon(I))
						I.Blend(rgb(0,0,0,255),ICON_MULTIPLY)
						II.Blend(I,ICON_ADD)
					iconlist["[initial(icon)];[icon_state];[IconHash2(icon(Base.icon,Base.icon_state))]"]=II
				icon=iconlist["[initial(icon)];[icon_state];[IconHash2(icon(Base.icon,Base.icon_state))]"]


	shrub
		//layer=2.91
		talloffset=4
		var/types=1
		stopdirs=15
		Render()
			if(!rendered)
				layer+=(((world.maxy-y)*0.005))
			rendered=1
			icon_state="[rand(1,types)-1],0"
		//LightInitialize()
		Unnamed
			icon='shrub.dmi'
			icon_state="0,0"
			types=2


	tree
		var/tmp
			icon/leaficon
			chopped=0 // Self-explanatory
			//center=1 // x coordinate of the trunks base (relative to the trunk, not the image)
			//diameter=1 // Width of trunk graphic
			//height=0 // Height of trunk graphic
			width=20 // Width (radius) of folliage (deviation from trunk)
			x_offset=0 // To move the folliage left/right off-center
			leaftypes=1 // Number of different leaf groups in the image
			toptaper=5 // slope/pixel from widest segment to tip of tree
			bottomtaper=5 // slope/pixel from widest segment to base of foliage
			midpoint = 0 // Widest part of the folliage
			midrange = 0 // Increase the range of the widest part of the folliage
						// (radius; number applies to both sides of the midpoint)
			leafstart=32 // Begin folliage at this height
			leafend=64 // End folliage at this height
			frontleaves=0 // =# of front leaves the tree has
			backleaves=0 // =# if this tree has back leaves--the image will need leaftypes many
			trunktypes=1 // Number of trunk types available in the image
			invertlayering=0 // By default, lower folliage is rendered above higher folliage
							// but some trees should be the opposite
			list/backupfoliage
			foliagecounter = 1
		talloffset=10
		stopdirs=1
		layer=2.95
		Render()
			overlays=null
			underlays=null
			backupfoliage = new /list()
			if(!rendered)
				trunktypes=rand(1,trunktypes)
				layer+=(((world.maxy-y)*0.0001))

			if(!chopped)
				//icon=initial(icon)
				icon_state="[trunktypes]"
				var/image/im=image(icon,,"[trunktypes]top",layer+2.4,)
				im.layer+=((world.maxy-y)*0.0001)
				overlays+=im
			else
				icon_state="[trunktypes]stump"
			var/treegrid/Tgrid=new(src)
			if(frontleaves)
				for(var/vv=1 to frontleaves)
					var/leaftype=rand(0,leaftypes-1)
					var/is="[leaftype]"

					var/image/im=image(leaficon,,is,layer+2.5,)
					var/list/point=Tgrid.GetPoint(src)
					im.pixel_x=point[1]
					im.pixel_y=point[2]
					im.layer+=(invertlayering)?(-0.0001*im.pixel_y):(0.0001*im.pixel_y)
					im.layer-=(0.0001*abs(im.pixel_x))
					im.layer+=((world.maxy-y)*0.0002)
					backupfoliage+=im
					/*var/image/shadow=image('shade.dmi',,"small shadow",layer-0.1,)
					shadow.pixel_x=im.pixel_x/2
					shadow.pixel_y=rand(-8,0)+talloffset-4
					overlays+=shadow*/

			if(backleaves)
				for(var/vv=1 to backleaves)
					var/leaftype=rand(0,leaftypes-1)
					var/is="[leaftype]b"

					var/image/im=image(leaficon,,is,layer+2,)
					var/list/point=Tgrid.GetPoint(src,4)
					im.pixel_x=point[1]
					im.pixel_y=point[2]
					backupfoliage+=im
					/*var/image/shadow=image('shade.dmi',,"small shadow",layer-0.1,)
					shadow.pixel_x=im.pixel_x/2
					shadow.pixel_y=rand(1,5)+talloffset-2
					overlays+=shadow*/
			UpdateFoliage()
			rendered=1
		proc
			Defoliate()
				foliagecounter--
				if(foliagecounter==0)
					UpdateFoliage()
			Foliate()
				foliagecounter++
				if(foliagecounter == 1)
					UpdateFoliage()
			UpdateFoliage()
				overlays.Remove(backupfoliage)
				if(foliagecounter > 0)
					overlays.Add((backupfoliage.Copy(1,min(backupfoliage.len,round(bounty * backupfoliage.len * 0.02)))))


		Rosewood
			name="rosewood"
			icon='Rosewood_trunk.dmi'
			leaficon='Rosewood_leaves.dmi'
			icon_state="1"
			pixel_x=-32
			trunktypes=2
			leaftypes=4
			width=32
			toptaper=0.025
			midpoint=50
			midrange=20
			bottomtaper=0
			//invert=1
			leafstart=20
			leafend=100
			frontleaves=22
			backleaves=10
			products=list(/obj/G/raw/ingredient/plant/rosewood_leaves,/obj/G/raw/ingredient/plant/rosewood_petals,
							/obj/G/raw/ingredient/bug/mason_beetle, /obj/G/raw/ingredient/bug/rosewood_farmer,
							/obj/G/raw/ingredient/bug/rosewood_aphid)
		Messicar
			name="messicar"
			icon='Messicar_trunk.dmi'
			leaficon='Messicar_leaves.dmi'
			icon_state="1"
			pixel_x=-32
			trunktypes=1
			leaftypes=3
			width=26
			toptaper=0.25
			midpoint=30
			midrange=10
			bottomtaper=0
			leafstart=18
			leafend=76
			frontleaves=14
			backleaves=10
			products=list(/obj/G/raw/ingredient/plant/messicar_leaves,/obj/G/raw/ingredient/plant/messicar_root,
							/obj/G/raw/ingredient/bug/mason_beetle,/obj/G/raw/ingredient/bug/drake_mantis)
		Shinder
			name="shinder"
			icon='Shinder_trunk.dmi'
			leaficon='Shinder_leaves.dmi'
			icon_state="1"
			trunktypes=1
			leaftypes=3
			width=14
			toptaper=0.1
			midpoint=0
			midrange=2
			bottomtaper=0
			leafstart=40
			leafend=108
			frontleaves=24
			backleaves=12
			products=list(/obj/G/raw/ingredient/plant/shinder_leaves,/obj/G/raw/ingredient/plant/shinder_sap,
							/obj/G/raw/ingredient/bug/mason_beetle)
		Palimone
			name="palimone"
			icon='Palimone_trunk.dmi'
			leaficon='Palimone_leaves.dmi'
			pixel_x=-32
			icon_state="1"
			trunktypes=1
			leaftypes=3
			width=22
			toptaper=0.8
			midpoint=50
			midrange=20
			bottomtaper=1
			//invert=1
			leafstart=20
			leafend=90
			frontleaves=22
			backleaves=12
			products=list(/obj/G/raw/ingredient/plant/palimone_leaves,/obj/G/raw/ingredient/plant/palimone_sap,
							/obj/G/raw/ingredient/bug/mason_beetle, /obj/G/raw/ingredient/bug/drake_mantis)


treegrid
	var/tmp/list/grid[]=list()
	New(obj/plant/tree/TT)
		//if(basetreegrids["[TT.type]"])
		//	grid=basetreegrids["[TT.type]"]
		//else
		for(var/xx=-TT.width to TT.width)
			grid["[xx]"]=new /list()
			for(var/yy=TT.leafstart to TT.leafend)
				grid["[xx]"]["[yy]"]=max(100-abs(round(50/TT.width)*xx),0) // The y bit needs to change
		//	basetreegrids["[TT.type]"]=grid

	proc/GetPoint(obj/plant/tree/TT,verticaloffset=0)
		var/done=0
		var/yi=0
		var/ex=0
		var/tries=0
		while(!done)
			yi=rand(TT.leafstart+verticaloffset,TT.leafend)
			if(TT.toptaper&&yi>TT.midpoint+TT.midrange)
				var/taperamnt=abs(round((yi-TT.midpoint-TT.midrange)*TT.toptaper))//abs(round(((TT.leafend-TT.midpoint-TT.midrange)/TT.toptaper)*(yi-TT.midpoint-TT.midrange)))
				if(taperamnt>TT.width)
					taperamnt=TT.width
				ex=rand(-TT.width+taperamnt,TT.width-taperamnt)

			else if(TT.bottomtaper&&yi<TT.midpoint-TT.midrange)
				var/taperamnt=abs(round((yi-TT.midpoint+TT.midrange)*TT.bottomtaper))//round(((TT.midpoint-TT.midrange-TT.leafstart)/TT.bottomtaper)*(TT.midpoint-TT.midrange-yi))
				if(taperamnt>TT.width)
					taperamnt=TT.width
				ex=rand(-TT.width+taperamnt,TT.width-taperamnt)
			else
				ex=rand(-TT.width,TT.width)
			ex=round(ex)
			yi=round(yi)
			if(prob(grid["[ex]"]["[yi]"]+(tries>10?(tries):0)))
				done=1
			else
				tries++
		for(var/ii=ex-12 to ex+12)
			if(abs(ii)<TT.width)
				for(var/jj=yi-12 to yi+12)
					if(jj>=TT.leafstart&&jj<=TT.leafend)
						grid["[ii]"]["[jj]"]-=(100-(abs(ex-ii)*10)-(abs(yi-jj)*10)) // were 5s
		ex+=-(TT.pixel_x)
		return list(ex,yi)


