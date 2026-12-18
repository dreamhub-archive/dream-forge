var/global/list/PaneLabels=list("ltt1","ltt2","ltb1","ltb2","lb1","lb2","ct1","ct2","cb1","cb2","rtt1",\
	"rtt2","rtb1","rtb2","rb1","rb2")

def/pane
	parent_type=/area
	var
		startlabel
	New()
		tag=desc
		..()
	MouseDrop(over_object,src_location,over_location,src_control,over_control)
		..()
		if(istype(over_object,/def/pane))
			usr.client.SwapPanes(src, over_object)
		else if(over_control&&findtext(over_control,"plbl_"))
			usr.client.SetPane(src, over_control)
	DblClick()
		// If in the second label, bring to first
		if(findtext(usr.client.settings[tag],"2"))
			var/vv = usr.client.settings[tag]
			vv = copytext(vv,1,findtext(vv,"2"))
			for(var/def/pane/PP in world)
				if(usr.client.settings[PP.tag]=="[vv]1")
					usr.client.SwapPanes(src,PP)


	Equipment
		desc="D_equipment"
		startlabel="ltt1"
	Inventory
		desc="D_inventory"
		startlabel="ltb1"
	Container
		desc="D_container"
		startlabel="lb1"
	Stats
		desc="D_stats"
		startlabel="rtt1"
	Skills
		desc="D_skills"
		startlabel="rtb1"
	Info
		desc="D_tips"
		startlabel="rb1"
	Target
		desc="D_target"
		startlabel="rb2"
	Communication
		desc="D_output"
		startlabel="cb1"
	Map
		desc="D_map"
		startlabel="ct1"
	Combat
		desc="D_combat"
		startlabel="rtb2"
	Party
		desc="D_party"
		startlabel="rtt2"
	Crafting
		desc="C_base"
		startlabel="ltt2"

client/proc
	UpdateLabels()
		var/list/usedlabels[]=list()
		var/list/unusedpanes[]=list()
		for(var/def/pane/PP in world)
			if(PP.startlabel)
				if(!settings[PP.tag])
					if(!(PP.startlabel in usedlabels))
						settings[PP.tag] = PP.startlabel
					else
						unusedpanes+=PP
				src<<output(PP, "plbl_[settings[PP.tag]]")
				if(findtext(settings[PP.tag],"1"))
					var/vv = copytext(settings[PP.tag],1,findtext(settings[PP.tag],"1"))
					winset(src, "B_[vv].child_[vv]", "top=[PP.tag]")
				usedlabels+=settings[PP.tag]
		for(var/yy in PaneLabels-usedlabels)
			if(unusedpanes.len)
				var/def/pane/PP=pick(unusedpanes)
				settings[PP.tag] = yy
				src<<output(PP, "plbl_[settings[PP.tag]]")
				if(findtext(settings[PP.tag],"1"))
					var/vv = copytext(settings[PP.tag],1,findtext(settings[PP.tag],"1"))
					winset(src, "B_[vv].child_[vv]", "top=[PP.tag]")
			else
				src<<output(null, "plbl_[yy]")


	SwapPanes(area/P1, area/P2)
		if(P1&&P2)
			var/tmplbl=settings[P1.tag]
			settings[P1.tag] = settings[P2.tag]
			settings[P2.tag] = tmplbl
			UpdateLabels()

	SetPane(area/P1, lbl)
		// Make sure nothing is stored there yet...
		var/vv = copytext(lbl,findtext(lbl,"_")+1)
		vv = copytext(vv,findtext(vv,"_")+1)
		for(var/def/pane/PP in world)
			if(settings[PP.tag]==vv)
				return SwapPanes(P1,PP)
		// Can't move it to an empty spot if it's in the number one label
		if(!findtext(settings[P1.tag],"1"))
			settings[P1.tag] = vv
		UpdateLabels()



