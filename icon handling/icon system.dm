// head is .005
// hair is .044
/*var/global/equiplist[]=list("ritemb"=-0.03,"litemb"=-0.03,\
"cloakb"=-0.01,"lgloveb"=0.001,"rgloveb"=0.001,"underwearbottom"=0.007,"underweartop"=0.007,\
"pants"=0.01,"footwear"=0.015,"shirt"=0.015,"chestarmor"=0.017,"vest"=0.02,"legarmor"=0.02,\
"neck"=0.03,"face"=0.035,"lglove"=0.05,"rglove"=0.05,"cloak"=0.043,"headgear"=0.044,\
"lshoulder"=0.045,"rshoulder"=0.045,"ritem"=0.055,"litem"=0.055)*/
// gloves were at .05
var/global/equiplist[]=list("ritem"=0.055,"litem"=0.055,\
"headgear"=0.045,"cloak"=0.043,"crown"=0.042,"rglove"=0.042,"lglove"=0.042,"face"=0.035,"neck"=0.03,\
"vest"=0.02,"chestarmor"=0.017,"legarmor"=0.016,"rshoulder"=0.046,"lshoulder"=0.046,\
"shirt"=0.015,"footwear"=0.015,"pants"=0.01,\
"underweartop"=0.007,"underwearbottom"=0.007,"rgloveb"=0.001,"lgloveb"=0.001,"cloakb"=-0.01,\
"ritemb"=-0.03,"litemb"=-0.03)


// Crown slot, two ring slots, forearms, wrists, ankles


obj/reflection
	name=""
	pixel_y=-29
	mouse_opacity=0
	animate_movement=SYNC_STEPS
	New(mob/M)
		if(M)
			loc=M.loc
			icon=M.icon
			icon_state="[M.icon_state] r"
			layer=M.layer-2.4
image/shadow
	name=""
	mouse_opacity=0
	pixel_y=-1

image/shade
	name=""
	mouse_opacity=0
	icon='shade.dmi'
	icon_state="10"

mob
	var/tmp/obj/reflection/reflection
	var/tmp/list/appliedicons[]=list()
	proc/iAdjust(t,i)
		// Memory Leak: first line ended with "icons["[t]"]=null"
		// Really look at this...
		if(isicon(icons["[t]"])){icons["[t]"]=null}//del icons["[t]"]}
		else icons["[t]"]=null
		if(isicon(i))
			icons["[t]"]=i
	proc/UpdateReflection()
		if(reflection)
			reflection.loc=loc
			reflection.dir=dir
	proc/Reflection(r)
		if(!reflection)
			reflection=new(src)
		reflection.invisibility=101
		reflection.layer=GetFloor()*6-4.4//1.6
		UpdateReflection()
		if(r<1){return 0}
		if(tmpmisc["swimming"]&&!(findtext(tmpmisc["swimming"],"shallow")))
			return 0
		reflection.invisibility=invisibility
		//if(r==2)
		//	reflection.layer=layer-2.4
	proc/AdjustHead()
		if(isicon(icons["head"]))
			overlays-=tmpmisc["tmpheadicon"]
			reflection.overlays-=tmpmisc["tmpheadicon"]
			var/tmp/icon/i=new(icons["head"])
			if(isicon(icons["headmask"])){i.Blend(icons["headmask"],ICON_ADD)}
			if(isicon(icons["neckmask"])){i.Blend(icons["neckmask"],ICON_ADD)}
			if(isicon(icons["facemask"])){i.Blend(icons["facemask"],ICON_ADD)}
			if(isicon(icons["crownmask"])){i.Blend(icons["crownmask"],ICON_ADD)}
			if(isicon(icons["footmask"])){i.Blend(icons["footmask"],ICON_ADD)}
			tmpmisc["tmpheadicon"] = image(i,,,FLOAT_LAYER+0.005)
			overlays += tmpmisc["tmpheadicon"]
			i.Flip(NORTH)
			tmpmisc["tmpheadiconref"] = image(i,,,FLOAT_LAYER+0.005)
			reflection.overlays += tmpmisc["tmpheadiconref"]
		if(isicon(icons["hair"]))
			overlays-=tmpmisc["tmphairicon"]
			reflection.overlays-=tmpmisc["tmphairicon"]
			var/tmp/icon/i=new(icons["hair"])
			if(isicon(icons["headmask"])){i.Blend(icons["headmask"],ICON_ADD)}
			if(isicon(icons["neckmask"])){i.Blend(icons["neckmask"],ICON_ADD)}
			if(isicon(icons["facemask"])){i.Blend(icons["facemask"],ICON_ADD)}
			if(isicon(icons["crownmask"])){i.Blend(icons["crownmask"],ICON_ADD)}
			if(isicon(icons["footmask"])){i.Blend(icons["footmask"],ICON_ADD)}
			tmpmisc["tmphairicon"] = image(i,,,FLOAT_LAYER+0.044)
			overlays += tmpmisc["tmphairicon"]
			i.Flip(NORTH)
			tmpmisc["tmphairiconref"] = image(i,,,FLOAT_LAYER+0.044)
			reflection.overlays += tmpmisc["tmphairiconref"]
		return

	proc/AdjustOne(v,rem)
		if(!v) return
		if(tmpmisc["swimming"]&&tmpmisc["swimming"]!="underwater"&&!(findtext(tmpmisc["swimming"],"shallow")))
			return AdjustSwim()
		Reflection(reflects["x[x]y[y]z[z]l[GetFloor()]"])
		underlays=null
		reflection.underlays=null
		var/icon/swim
		var/diffx=0
		var/diffy=0
		if(findtext(tmpmisc["swimming"],"shallow")){swim=new('swim.dmi',"shallow");swim=swapcolors(swim,"[copytext(tmpmisc["swimming"],findtext(tmpmisc["swimming"],":")+1)]")}
		AdjustHead()
		if(!icons[v])
			// Memory leak?
			icons-=v
			return
		if(isicon(icons[v]))
			var/e=iconoffsets[v]
			diffx=text2num(copytext(e,findtext(e,"@x")+2,findtext(e,"@y")))
			diffy=text2num(copytext(e,findtext(e,"@y")+2,))
			if(v in equiplist)
				if(rem)
					appliedicons-=e
					var/icon/ii = icon(icons[v])
					//var/icon/ii=icon(iconlist["[copytext(e,1,findtext(e,"__"))]"],copytext(e,findtext(e,"__")+2))
					if(isicon(icons["footmask"])){ii.Blend(icons["footmask"],ICON_ADD)}
					var/image/I=image(ii,,copytext(e,findtext(e,"__")+2,findtext(e,"@")),FLOAT_LAYER+equiplist[v])
					ii.Flip(NORTH)
					var/image/RI=image(ii,,"[copytext(e,findtext(e,"__")+2,findtext(e,"@"))] r",FLOAT_LAYER+equiplist[v])
					I:pixel_x+=diffx
					I:pixel_y+=diffy
					RI:pixel_x+=diffx
					RI:pixel_y-=diffy
					overlays-=I
					reflection.overlays-=RI
					// Memory leak
					icons[v]=null
					//del icons[v]
				else if(!(e in appliedicons))
					appliedicons+=e
					var/icon/ii = icon(icons[v])
					//var/icon/ii=icon(iconlist["[copytext(e,1,findtext(e,"__"))]"],copytext(e,findtext(e,"__")+2))
					if(isicon(icons["footmask"])){ii.Blend(icons["footmask"],ICON_ADD)}
					var/image/I=image(ii,,copytext(e,findtext(e,"__")+2,findtext(e,"@")),FLOAT_LAYER+equiplist[v])
					ii.Flip(NORTH)
					var/image/RI=image(ii,,"[copytext(e,findtext(e,"__")+2,findtext(e,"@"))] r",FLOAT_LAYER+equiplist[v])
					I:pixel_x+=diffx
					I:pixel_y+=diffy
					RI:pixel_x+=diffx
					RI:pixel_y-=diffy
					overlays+=I
					reflection.overlays+=RI

			e=iconoffsets["[v]b"]
			if("[v]b" in equiplist)
				if(rem)
					appliedicons-=e
					var/icon/ii = icon(icons["[v]b"])
					//var/icon/ii=icon(iconlist["[copytext(e,1,findtext(e,"__"))]"],copytext(e,findtext(e,"__")+2))
					if(isicon(icons["footmask"])){ii.Blend(icons["footmask"],ICON_ADD)}
					var/image/I=image(ii,,copytext(e,findtext(e,"__")+2,findtext(e,"@")),FLOAT_LAYER+equiplist["[v]b"])
					ii.Flip(NORTH)
					var/image/RI=image(ii,,"[copytext(e,findtext(e,"__")+2,findtext(e,"@"))] r",FLOAT_LAYER+equiplist["[v]b"])
					I:pixel_x-=diffx
					I:pixel_y+=diffy
					RI:pixel_x-=diffx
					RI:pixel_y-=diffy
					overlays-=I
					reflection.overlays-=RI
					// Memory leak
					icons["[v]b"]=null // Removed deletes from this stuff
					//del icons["[v]b"]
				else if(!(e in appliedicons))
					appliedicons+=e
					var/icon/ii = icon(icons["[v]b"])
					//var/icon/ii=icon(iconlist["[copytext(e,1,findtext(e,"__"))]"],copytext(e,findtext(e,"__")+2))
					if(isicon(icons["footmask"])){ii.Blend(icons["footmask"],ICON_ADD)}
					var/image/I=image(ii,,copytext(e,findtext(e,"__")+2,findtext(e,"@")),FLOAT_LAYER+equiplist["[v]b"])
					ii.Flip(NORTH)
					var/image/RI=image(ii,,"[copytext(e,findtext(e,"__")+2,findtext(e,"@"))] r",FLOAT_LAYER+equiplist["[v]b"])
					I:pixel_x-=diffx
					I:pixel_y+=diffy
					RI:pixel_x-=diffx
					RI:pixel_y-=diffy
					overlays+=I
					reflection.overlays+=RI
		if(findtext(tmpmisc["swimming"],"shallow"))
			overlays+=image(swim,,,FLOAT_LAYER+0.4)
			underlays+=new /image/shadow('fx.dmi',,"shadow",,FLOAT_LAYER-0.5)
		else
			underlays+=new /image/shadow('fx.dmi',,"shadow",,FLOAT_LAYER-0.5)
		//Reflection(reflects["x[x]y[y]z[z]l[GetFloor()]"]) // This was commented out.


	proc/Adjust()
		if(flipped) return AdjustFlipped()
		if(tmpmisc["swimming"]&&tmpmisc["swimming"]!="underwater"&&!(findtext(tmpmisc["swimming"],"shallow")))
			return AdjustSwim()
		var/icon/WIP=icon(iconlist["[sourcei];[pri_clr];[sec_clr]"])
		if(isicon(icons["footmask"])){WIP.Blend(icons["footmask"],ICON_ADD)}
		icon=WIP
		Reflection(reflects["x[x]y[y]z[z]l[GetFloor()]"])
		overlays=null
		underlays=null
		reflection.icon=icon
		reflection.overlays=null
		reflection.underlays=null
		var/icon/swim
		appliedicons=new /list()
		if(!icon) return
		else if(findtext(tmpmisc["swimming"],"shallow")){swim=new('swim.dmi',"shallow");swim=swapcolors(swim,"[copytext(tmpmisc["swimming"],findtext(tmpmisc["swimming"],":")+1)]")}
		AdjustHead()
		for(var/v in equiplist)
			// Memory leak?
			if(!(v in icons)){continue}
			if(!icons[v]){icons-=v;continue}
			var/e=iconoffsets[v]
			if(e in appliedicons){continue}
			appliedicons+=e
			// Right up there.
			if(isicon(icons[v]))
				var/diffx=0
				var/diffy=0
				diffx=text2num(copytext(e,findtext(e,"@x")+2,findtext(e,"@y")))
				diffy=text2num(copytext(e,findtext(e,"@y")+2,))
				var/icon/ii = icon(icons[v])
				//var/icon/ii=icon(iconlist["[copytext(e,1,findtext(e,"__"))]"],copytext(e,findtext(e,"__")+2))
				if(isicon(icons["footmask"])){ii.Blend(icons["footmask"],ICON_ADD)}
				var/image/I=image(ii,,copytext(e,findtext(e,"__")+2,findtext(e,"@")),FLOAT_LAYER+equiplist[v])
				ii.Flip(NORTH)
				var/image/RI=image(ii,,"[copytext(e,findtext(e,"__")+2,findtext(e,"@"))] r",FLOAT_LAYER+equiplist[v])
				if(copytext(v,lentext(v))=="b")
					I:pixel_x-=diffx
					I:pixel_y+=diffy
					RI:pixel_x-=diffx
					RI:pixel_y-=diffy
				else
					I:pixel_x+=diffx
					I:pixel_y+=diffy
					RI:pixel_x+=diffx
					RI:pixel_y-=diffy
				overlays+=I
				reflection.overlays+=RI

		if(findtext(tmpmisc["swimming"],"shallow"))
			overlays+=image(swim,,,FLOAT_LAYER+0.4)
			underlays+=new /image/shadow('fx.dmi',,"shadow",,FLOAT_LAYER-0.5)
		else if(!icons["footmask"])
			underlays+=new /image/shadow('fx.dmi',,"shadow",,FLOAT_LAYER-0.5)
		if(client&&client.titlescreen&&client.selectedchar==src)
			overlays+=/HUD/creation/selector
		if(istype(src,/PC)&&client&&client.settings["dither"]){for(var/HUD/dithercontroller/d in client.screen){d.Update()}}
		var/image/marker/MM = markers["party"]
		if(MM&&MM.layer!=layer-1.5)
			AdjustMarkers()
		return


	proc/AdjustSwim()
		overlays=null
		underlays=null
		icon=null
		var/icon/ripple=new('swim.dmi',"deep");ripple.Shift(2,10);ripple=swapcolors(ripple,tmpmisc["swimming"])
		if(isicon(icons["head"]))
			var/tmp/icon/i=new(icons["head"])
			if(isicon(icons["headmask"])){i.Blend(icons["headmask"],ICON_ADD)}
			if(isicon(icons["neckmask"])){i.Blend(icons["neckmask"],ICON_ADD)}
			if(isicon(icons["facemask"])){i.Blend(icons["facemask"],ICON_ADD)}
			if(isicon(icons["crownmask"])){i.Blend(icons["crownmask"],ICON_ADD)}
			i.Blend(icon('swim.dmi',"deepmask"),ICON_ADD)
			i.Shift(2,10)
			ripple.Blend(i,ICON_OVERLAY)
		for(var/vv in list("neck","face","crown","headgear"))
			if(icons[vv])
				var/ee=iconoffsets[vv]
				var/diffy=text2num(copytext(ee,findtext(ee,"@y")+2,))
				var/icon/i = icon(icons[vv])
				//var/icon/i=new(iconlist["[copytext(ee,1,findtext(ee,"__"))]"],copytext(ee,findtext(ee,"__")+2,findtext(ee,"@")))
				i.Blend(icon('swim.dmi',"deepmask"),ICON_ADD)
				i.Shift(2,10-diffy)
				ripple.Blend(i,ICON_OVERLAY)
		if(isicon(icons["hair"]))
			var/tmp/icon/i=new(icons["hair"])
			if(isicon(icons["headmask"])){i.Blend(icons["headmask"],ICON_ADD)}
			if(isicon(icons["neckmask"])){i.Blend(icons["neckmask"],ICON_ADD)}
			if(isicon(icons["facemask"])){i.Blend(icons["facemask"],ICON_ADD)}
			if(isicon(icons["crownmask"])){i.Blend(icons["crownmask"],ICON_ADD)}
			i.Blend(icon('swim.dmi',"deepmask"),ICON_ADD)
			i.Shift(2,10)
			ripple.Blend(i,ICON_OVERLAY)
		for(var/vv in list("headgear","cloak"))
			if(icons[vv])
				var/ee=iconoffsets[vv]
				var/diffy=text2num(copytext(ee,findtext(ee,"@y")+2,))
				var/icon/i = icon(icons[vv])
				i.Blend(icon('swim.dmi',"deepmask"),ICON_ADD)
				i.Shift(2,10-diffy)
				ripple.Blend(i,ICON_OVERLAY)
		var/image/i=image(ripple,,,FLOAT_LAYER-1)
		i.pixel_y=10
		underlays+=i
		ripple=new('swim.dmi',"swim");ripple=swapcolors(ripple,tmpmisc["swimming"],"water")
		i=image(ripple,,,FLOAT_LAYER-2.1)
		underlays+=i


	proc/AdjustFlipped()
		if(!flipped) Adjust()
		var/icon/WIP=icon(iconlist["[sourcei];[pri_clr];[sec_clr]"])
		WIP.Turn(flipped)
		if(isicon(icons["footmask"])){WIP.Blend(icons["footmask"],ICON_ADD)}
		icon=WIP
		overlays=null
		underlays=null
		reflection.overlays=null
		reflection.underlays=null
		reflection.icon=null
		appliedicons=new /list()
		if(isicon(icons["head"]))
			var/tmp/icon/i=new(icons["head"])
			if(isicon(icons["headmask"])){i.Blend(icons["headmask"],ICON_ADD)}
			if(isicon(icons["neckmask"])){i.Blend(icons["neckmask"],ICON_ADD)}
			if(isicon(icons["facemask"])){i.Blend(icons["facemask"],ICON_ADD)}
			if(isicon(icons["crownmask"])){i.Blend(icons["crownmask"],ICON_ADD)}
			i.Turn(flipped)
			if(isicon(icons["footmask"])){i.Blend(icons["footmask"],ICON_ADD)}
			overlays+=image(i,,,FLOAT_LAYER+0.005)
		if(isicon(icons["hair"]))
			var/tmp/icon/i=new(icons["hair"])
			if(isicon(icons["headmask"])){i.Blend(icons["headmask"],ICON_ADD)}
			if(isicon(icons["neckmask"])){i.Blend(icons["neckmask"],ICON_ADD)}
			if(isicon(icons["facemask"])){i.Blend(icons["facemask"],ICON_ADD)}
			if(isicon(icons["crownmask"])){i.Blend(icons["crownmask"],ICON_ADD)}
			i.Turn(flipped)
			if(isicon(icons["footmask"])){i.Blend(icons["footmask"],ICON_ADD)}
			overlays+=image(i,,,FLOAT_LAYER+0.044)
		for(var/v in equiplist)
			// Memory leak?
			if(!(v in icons)){continue}
			if(!icons[v]){icons-=v;continue}
			var/e=iconoffsets[v]
			if(e in appliedicons){continue}
			appliedicons+=e
			// Right up there.
			if(isicon(icons[v]))
				var/diffx=0
				var/diffy=0
				var/icon/ii = icon(icons[v])
				diffx=text2num(copytext(e,findtext(e,"@x")+2,findtext(e,"@y")))
				diffy=text2num(copytext(e,findtext(e,"@y")+2,))
				//var/icon/ii=icon(iconlist["[copytext(e,1,findtext(e,"__"))]"],copytext(e,findtext(e,"__")+2,findtext(e,"@")))
				ii.Turn(flipped)
				if(isicon(icons["footmask"])){ii.Blend(icons["footmask"],ICON_ADD)}
				var/image/I=image(ii,FLOAT_LAYER+equiplist[v])
				if(copytext(v,lentext(v))=="b")
					I:pixel_x-=diffx
					I:pixel_y+=diffy
				else
					I:pixel_x+=diffx
					I:pixel_y+=diffy
				overlays+=I

		if(client&&client.titlescreen&&client.selectedchar==src)
			overlays+=/HUD/creation/selector
		if(istype(src,/PC)&&client&&client.settings["dither"]){for(var/HUD/dithercontroller/d in client.screen){d.Update()}}
		var/image/marker/MM = markers["party"]
		if(MM&&MM.layer!=layer-1.5)
			AdjustMarkers()
		return



