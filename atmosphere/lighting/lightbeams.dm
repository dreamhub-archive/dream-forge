var/list/rayoffsets[]=list()
map/lightbeam
	Initialize()
		..()
		Change(startintensity,0)
		loc=locate(x+rayoffsets["[initial(icon)];[initial(icon_state)];[dir];[distance];[_x];[_y];x"],y+rayoffsets["[initial(icon)];[initial(icon_state)];[dir];[distance];[_x];[_y];y"],z)

	primarypiece=-1
	dir=NORTH // Set dir to direction of source light
	layer=5
	var/_x=1 // Set to dimension of print
	var/_y=1 // Set to dimension of print
	var/width=0 // If left at 0, it will make an approximation based on x
	var/distance=4 // Number of squares to trace the rays back
	var/color_=0 // 0=sun, 1=sorrow, 2=tranquility--this is used internally
	var/intensity=0 // Used internally
	var/startintensity=2

	proc/Change(Intensity,Color)
		if(color!=Color&&intensity>0)
			Render(1,color)
			intensity--
			spawn(5) Change(Intensity,Color)
		else if(intensity>Intensity)
			Render(1,color)
			intensity--
			spawn(5) Change(Intensity,Color)
		else
			color=Color
			if(intensity<Intensity)
				Render(0,color)
				intensity++
				spawn(5) Change(Intensity,Color)


	proc/Render(subtract=0,Color=0)
		if(!iconlist["ray_[initial(icon)];[initial(icon_state)];[dir];[distance];[_x];[_y];[color]"])
			Generate_States()
		icon=iconlist["ray_[initial(icon)];[initial(icon_state)];[dir];[distance];[_x];[_y];[color]"]
		var/base=initial(icon_state)
		for(var/xx=rayoffsets["[initial(icon)];[initial(icon_state)];[dir];[distance];[_x];[_y];minx"] to rayoffsets["[initial(icon)];[initial(icon_state)];[dir];[distance];[_x];[_y];maxx"])
			for(var/yy=rayoffsets["[initial(icon)];[initial(icon_state)];[dir];[distance];[_x];[_y];miny"] to rayoffsets["[initial(icon)];[initial(icon_state)];[dir];[distance];[_x];[_y];maxy"])
				if("[base][xx],[yy]" in icon_states(icon))
					var/image/II=new(icon,,"[base][xx],[yy]",,layer)
					II.pixel_x=32*(xx-rayoffsets["[initial(icon)];[base];[dir];[distance];[_x];[_y];x"])
					II.pixel_y=32*(yy-rayoffsets["[initial(icon)];[base];[dir];[distance];[_x];[_y];y"])
					if(subtract) overlays-=II
					else overlays+=II
				if("[base]_beam[xx],[yy]" in icon_states(icon))
					var/image/II=new(icon,,"[base]_beam[xx],[yy]",,layer)
					II.pixel_x=32*(xx-rayoffsets["[initial(icon)];[base];[dir];[distance];[_x];[_y];x"])
					II.pixel_y=32*(yy-rayoffsets["[initial(icon)];[base];[dir];[distance];[_x];[_y];y"])
					if(subtract) overlays-=II
					else overlays+=II

	proc/GenerateDust()
		if(iconlist["dustmotes"]) return
		var/icon/DustMotes=icon('lightbeam.dmi')
		for(var/dd in list(1,2,4,5,6,8,9,10))
			for(var/vv=1 to 20)
				var/icon/TmpIcon=icon('motes.dmi')
				TmpIcon.Shift(1,rand(-31,31),1)
				TmpIcon.Shift(4,rand(-31,31),1)
				var/framenum=1
				var/displayframe=rand(4,6)
				var/dir=pick(4,8)
				var/numofframes=rand(10,25)
				while(framenum<numofframes)
					if(framenum<=displayframe)
						DustMotes.Insert(icon(TmpIcon,"mote;[dd][(framenum==1||framenum==displayframe)?"b":""]"),"motes;[dd];[vv]",,framenum,,1)
						TmpIcon.Shift(dir,1,1)
					else
						DustMotes.Insert(icon('motes.dmi',"blank"),"motes;[dd];[vv]",,framenum,,1)
					framenum++
		iconlist["dustmotes"]=DustMotes

	proc/Generate_States()
		// Don't do extra work; if icons have been generated for a similar object, just use those
		if(iconlist["ray_[initial(icon)];[initial(icon_state)];[dir];[distance];[_x];[_y];[0]"]) return 0
		var/turf/Source=loc
		var/dd=distance
		while(dd>0)
			dd--
			Source=get_step(Source,dir)
		var/icon/FinalIcon=icon('lightbeam.dmi')
		var/xoffset=-1
		var/yoffset=-1
		var/maxx=0
		var/maxy=0
		var/minx=0
		var/miny=0
		// Assume bottom lefthand corner unless source light is positioned as such
		if(Source.x>x||(!distance&&(dir&4)==4))
			xoffset=-_x
		if(Source.y>y||(!distance&&(dir&1)==1))
			yoffset=-_y

		// Build icon states
		var/base=initial(icon_state)
		for(var/xx=1 to _x) // -xdist to _x-1
			for(var/yy=1 to _y) // -ydist to _y-1
				var/icon/BaseIcon=icon(icon,"[initial(icon_state)][xx],[yy]")
				BaseIcon.Blend(rgb(0,0,0),ICON_MULTIPLY)
				for(var/vv=0 to 4)
					var/icon/TmpIcon1=icon(BaseIcon)
					TmpIcon1.Shift(dir,2**vv)
					BaseIcon.Blend(TmpIcon1,ICON_OVERLAY)
				var/icon/NextIcon=icon(BaseIcon)
				for(var/vv=0 to 4)
					var/icon/TmpIcon1=icon(NextIcon)
					TmpIcon1.Shift(turn(dir,180),2**vv)
					NextIcon.Blend(TmpIcon1,ICON_OVERLAY)

				if(xoffset+xx>maxx)
					maxx=xoffset+xx
				if(yoffset+yy>maxy)
					maxy=yoffset+yy
				if(xoffset+xx<minx)
					minx=xoffset+xx
				if(yoffset+yy<miny)
					miny=yoffset+yy
				FinalIcon=icon(InsertState(FinalIcon,BaseIcon,"[base]_beam[xoffset+xx],[yoffset+yy]"))

				// Add next icon to subsequent spaces
				var/turf/coords=locate(x,y,1)
				if((dir&4)==4||(dir&8)==8)
					while(abs(coords.x-x)-abs(xoffset+xx)<abs(Source.x-x))
						coords=get_step(coords,dir)
						if(xoffset+xx+(coords.x-x)>maxx)
							maxx=xoffset+xx+(coords.x-x)
						if(yoffset+yy+(coords.y-y)>maxy)
							maxy=yoffset+yy+(coords.y-y)
						if(xoffset+xx+(coords.x-x)<minx)
							minx=xoffset+xx+(coords.x-x)
						if(yoffset+yy+(coords.y-y)<miny)
							miny=yoffset+yy+(coords.y-y)
						FinalIcon=InsertState(FinalIcon,NextIcon,"[base]_beam[xoffset+xx+(coords.x-x)],[yoffset+yy+(coords.y-y)]")
				else
					while(abs(coords.y-y)-abs(yoffset+yy)<abs(Source.y-y))
						coords=get_step(coords,dir)
						if(xoffset+xx+(coords.x-x)>maxx)
							maxx=xoffset+xx+(coords.x-x)
						if(yoffset+yy+(coords.y-y)>maxy)
							maxy=yoffset+yy+(coords.y-y)
						if(xoffset+xx+(coords.x-x)<minx)
							minx=xoffset+xx+(coords.x-x)
						if(yoffset+yy+(coords.y-y)<miny)
							miny=yoffset+yy+(coords.y-y)
						FinalIcon=InsertState(FinalIcon,NextIcon,"[base]_beam[xoffset+xx+(coords.x-x)],[yoffset+yy+(coords.y-y)]")
				if(dir in list(5,6,9,10))
					var/icon/CompIcon=icon(NextIcon)
					CompIcon.Shift(turn(dir,-135),31)
					CompIcon.Shift(turn(dir,-45),1)
					for(var/vv=0 to 4)
						var/icon/TmpIcon1=icon(CompIcon)
						TmpIcon1.Shift(dir,2**vv)
						CompIcon.Blend(TmpIcon1,ICON_OVERLAY)
					coords=get_step(src,turn(dir,45))
					while(abs(coords.x-x)-abs(xoffset+xx)<=abs(Source.x-x))
						if(xoffset+xx+(coords.x-x)>maxx)
							maxx=xoffset+xx+(coords.x-x)
						if(yoffset+yy+(coords.y-y)>maxy)
							maxy=yoffset+yy+(coords.y-y)
						if(xoffset+xx+(coords.x-x)<minx)
							minx=xoffset+xx+(coords.x-x)
						if(yoffset+yy+(coords.y-y)<miny)
							miny=yoffset+yy+(coords.y-y)
						FinalIcon=InsertState(FinalIcon,CompIcon,"[base]_beam[xoffset+xx+(coords.x-x)],[yoffset+yy+(coords.y-y)]")
						coords=get_step(coords,dir)

					CompIcon=icon(NextIcon)
					CompIcon.Shift(turn(dir,135),31)
					CompIcon.Shift(turn(dir,45),1)
					for(var/vv=0 to 4)
						var/icon/TmpIcon1=icon(CompIcon)
						TmpIcon1.Shift(dir,2**vv)
						CompIcon.Blend(TmpIcon1,ICON_OVERLAY)
					coords=get_step(src,turn(dir,-45))
					while(abs(coords.x-x)-abs(xoffset+xx)<=abs(Source.x-x))
						if(xoffset+xx+(coords.x-x)>maxx)
							maxx=xoffset+xx+(coords.x-x)
						if(yoffset+yy+(coords.y-y)>maxy)
							maxy=yoffset+yy+(coords.y-y)
						if(xoffset+xx+(coords.x-x)<minx)
							minx=xoffset+xx+(coords.x-x)
						if(yoffset+yy+(coords.y-y)<miny)
							miny=yoffset+yy+(coords.y-y)
						FinalIcon=InsertState(FinalIcon,CompIcon,"[base]_beam[xoffset+xx+(coords.x-x)],[yoffset+yy+(coords.y-y)]")
						coords=get_step(coords,dir)


		// Render the final product
		var/icon/SunIcon=icon('lightbeam.dmi')
		var/icon/SorrowIcon=icon('lightbeam.dmi')
		var/icon/TranquilityIcon=icon('lightbeam.dmi')
		if(maxx>4)
			rayoffsets["[initial(icon)];[base];[dir];[distance];[_x];[_y];x"]=maxx-4
		if(maxy>4)
			rayoffsets["[initial(icon)];[base];[dir];[distance];[_x];[_y];y"]=maxy-4
		if(minx<-4)
			rayoffsets["[initial(icon)];[base];[dir];[distance];[_x];[_y];x"]=minx+4
		if(miny<-4)
			rayoffsets["[initial(icon)];[base];[dir];[distance];[_x];[_y];y"]=miny+4
		rayoffsets["[initial(icon)];[base];[dir];[distance];[_x];[_y];maxx"]=maxx
		rayoffsets["[initial(icon)];[base];[dir];[distance];[_x];[_y];minx"]=minx
		rayoffsets["[initial(icon)];[base];[dir];[distance];[_x];[_y];maxy"]=maxy
		rayoffsets["[initial(icon)];[base];[dir];[distance];[_x];[_y];miny"]=miny
		for(var/xx=minx to maxx)
			for(var/yy=miny to maxy)
				if("[base]_beam[xx],[yy]" in icon_states(FinalIcon))
					var/icon/II=icon(FinalIcon,"[base]_beam[xx],[yy]")
					if(yy==rayoffsets["[initial(icon)];[base];[dir];[distance];[_x];[_y];y"]+4)
						II.Shift(1,1)
					if(xx==rayoffsets["[initial(icon)];[base];[dir];[distance];[_x];[_y];x"]+4)
						II.Shift(4,1)
					if(yy==rayoffsets["[initial(icon)];[base];[dir];[distance];[_x];[_y];y"]-4)
						II.Shift(2,1)
					if(xx==rayoffsets["[initial(icon)];[base];[dir];[distance];[_x];[_y];x"]-4)
						II.Shift(8,1)

					if(!iconlist["dustmotes"]) GenerateDust()
					II.Blend(icon(iconlist["dustmotes"],"motes;[dir];[rand(1,20)]"),ICON_AND)
					var/icon/II2=icon(II)
					var/icon/II3=icon(II)
					II.Blend(rgb(255,255,200,50),ICON_ADD)
					II2.Blend(rgb(255,150,150,50),ICON_ADD)
					II3.Blend(rgb(150,255,255,50),ICON_ADD)
					SunIcon=icon(InsertState(SunIcon,II,"[base]_beam[xx],[yy]",,4))
					SorrowIcon=icon(InsertState(SorrowIcon,II2,"[base]_beam[xx],[yy]",,4))
					TranquilityIcon=icon(InsertState(TranquilityIcon,II3,"[base]_beam[xx],[yy]",,4))
		for(var/xx=1 to _x)
			for(var/yy=1 to _y)
				var/icon/TmpIcon=icon(initial(icon),"[base][xx],[yy]")
				TmpIcon.Blend(rgb(100,100,50,25),ICON_ADD)
				SunIcon=icon(InsertState(SunIcon,TmpIcon,"[base][xx+xoffset],[yy+yoffset]",,4))
				TmpIcon=icon(initial(icon),"[base][xx],[yy]")
				TmpIcon.Blend(rgb(100,50,50,25),ICON_ADD)
				SorrowIcon=icon(InsertState(SorrowIcon,TmpIcon,"[base][xx+xoffset],[yy+yoffset]",,4))
				TmpIcon=icon(initial(icon),"[base][xx],[yy]")
				TmpIcon.Blend(rgb(25,75,100,25),ICON_ADD)
				TranquilityIcon=icon(InsertState(TranquilityIcon,TmpIcon,"[base][xx+xoffset],[yy+yoffset]",,4))
		iconlist["ray_[initial(icon)];[initial(icon_state)];[dir];[distance];[_x];[_y];[0]"]=SunIcon
		iconlist["ray_[initial(icon)];[initial(icon_state)];[dir];[distance];[_x];[_y];[1]"]=SorrowIcon
		iconlist["ray_[initial(icon)];[initial(icon_state)];[dir];[distance];[_x];[_y];[2]"]=TranquilityIcon

proc/InsertState(icon/Original,icon/Addition,state,frame,delay=1)
	if(!Original||!Addition) return null
	var/icon/TmpIcon=icon(Addition)
	if(state in icon_states(Original))
		TmpIcon.Blend(icon(Original,state),ICON_OVERLAY)
	Original.Insert(TmpIcon,state,,frame,,delay)
	return Original
