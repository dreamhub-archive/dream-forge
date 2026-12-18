var/global/list/iconhash = list()	// list of icon hash values indexed by icon \ref
var/global/list/solidicons[]=list()
var/global/list/emptyicons[]=list()

// This function was borrowed from ShadowDarke =)
proc/IconHash(icon/icon,iconref)
	if(istext(icon))	// it's a reference
		icon = locate(icon)
	if(!isicon(icon)||!icon||!iconref) return
	if(!iconhash[iconref])	// not hashed yet
		var/savefile/S = new()
		S << icon
		var/text = S.ExportText()
		del(S)
		iconhash[iconref] = md5(text)
	return iconhash[iconref]
proc/IconHash2(icon/icon)
	if(istext(icon))	// it's a reference
		icon = locate(icon)
	if(!isicon(icon)) return
	var/savefile/S = new()
	S << icon
	var/text = S.ExportText()
	del(S)
	return md5(text)

var/bignumber=0
proc/SolidIcon(icon,index,icon_state) // Rename these
	if(!icon||!index||!icon_state){return 0}
	if(solidicons[index]==1)
		return 1
	else if(solidicons[index]==-1)
		return 0
	else
		var/state=icon_state
		var/icon/I=icon(icon,state)
		I.Blend(rgb(0,0,0,255),ICON_MULTIPLY)
		if(IconHash(I,index)==IconHash(icon('shade.dmi',""),"black"))
			solidicons[index]=1
			return 1
		else
			solidicons[index]=-1
			return 0
proc/EmptyIcon(icon,index,icon_state) // Rename these
	if(!icon||!index||!icon_state){return 0}
	if(emptyicons[index]==1)
		return 1
	else if(emptyicons[index]==-1)
		return 0
	else
		var/state=icon_state
		var/icon/I=icon(icon,state)
		if(IconHash(I,index)==IconHash(icon('shade.dmi',"mask"),"empty"))
			emptyicons[index]=1
			return 1
		else
			emptyicons[index]=-1
			return 0



turf/proc/SolidLoc(fl)
	var/icon/II=new('shade.dmi',"mask")
	var/index
	for(var/map/m in src)
		if(m.sourcei&&m.GetFloor()==fl)
			index+=":[m.sourcei];[m.icon_state]"
			if(solidicons[index]==1)
				return 1
			else if(solidicons[index]==-1)
				return 0
			else
				var/state=m.icon_state
				if(m.maskstate) state=m.maskstate
				var/icon/I=icon(m.icon,state)
				I.Blend(rgb(0,0,0,255),ICON_MULTIPLY)
				//I.Shift(NORTH,pixel_y)
				//I.Shift(EAST,pixel_x)
				II.Blend(I,ICON_OVERLAY)
				if(IconHash(II,index)==IconHash(icon('shade.dmi',""),"black"))
					solidicons[index]=1
					return 1
	if(index)
		solidicons[index]=-1
	return 0

mob/var/tmp/flipped=0