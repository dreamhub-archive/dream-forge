mob
	var/tmp/list/image/markers[]=list()
	var/tmp/Social/Party/party
	var/tmp/mob/targetedby[]=list()
	MouseDrop(over_object,src_location,over_location,src_control,over_control,params)
		..()
		if(over_control=="D_party.party"&&src_control!="D_party.party"&&!usr.InParty(src)&&(src!=usr))
			if(!usr.party)
				usr.party = new(usr,"freelance","blue","gold","silver")
			if(usr.party&&usr.party.leader==usr)
				if(istype(src,/PC))
					usr.InviteToParty(src)
				//else
				//	AddToParty(src)
		else if(src_control=="D_party.party"&&over_control!="D_party.party"&&usr.InParty(src))
			if(usr.party&&(usr.party.leader==usr||usr==src))
				usr.party.RemMember(src)
	proc
		SetupMarkers()
			for(var/vv in list("ally","party","enemy"))
				var/image/marker/MM = new('marker.dmi',src,vv,FLOAT_LAYER-1,)
				MM.invisibility=invisibility
				markers[vv]=MM
		AdjustMarkers()
			for(var/vv in list("ally","party","enemy"))
				var/image/marker/MM = markers[vv]
				MM.layer=FLOAT_LAYER-1
				MM.invisibility=invisibility
		ShowMarker(mob/MM,tt)
			if(tt&&MM.client&&markers[tt])
				MM<<markers[tt]
		RemMarker(mob/MM,tt)
			if(tt&&MM.client)
				MM.client.images-=markers[tt]



		AddToParty(mob/MM)
			if(!party)
				party = new(src,"freelance","blue","gold","silver")
			party.AddMember(MM)
		RemFromParty(mob/MM)
			if(party)
				party.RemMember(MM)
		ToggleParty(mob/MM)
			if(!party||!(MM in party.members))
				AddToParty(MM)
			else
				RemFromParty(MM)
		InParty(mob/MM)
			if(party&&(MM in party.members))
				return 1
			else
				return 0
		InviteToParty(mob/MM)
			if(!istype(MM,/mob/Humanoid))
				return 0
			if(!party)
				party = new(src,"freelance","blue","gold","silver")
			var/ret=party.Invite(MM)
			usr<<ret

/*	DblClick()
		if(usr!=src)
			usr.ToggleParty(src)*/




Social
	Party_Invite
		parent_type=/obj
		var/tmp/Social/Party/party
		var/tmp/mob/invited
		New(Social/Party/PP,mob/II)
			if(!PP||!II)
				del src
				return 0
			party=PP
			invited=II
			tag="PI_[PP.name];[II.tag]"
			name=PP.name
			..()
		DblClick()
			..()
			if(usr==invited)
				party.AddMember(usr)
				for(var/Social/Party_Invite/PI)
					if(PI.invited==src&&PI!=src)
						spawn(){del PI}
				del src
			else if(party&&usr==party.leader)
				del src
		Del()
			var/tmp/Social/Party/tmpparty=party
			party=null
			tmpparty.UpdateMembers(invited)
			..()

	Party
		parent_type=/obj
		var
			mob/leader
			mob/list/members[]=list()
			affiliation="none"
		pri_clr="blue"
		sec_clr="gold"
		ter_clr="silver"

		New(mob/MM, aff, pc, sc, tc)
			SetLeader(MM)

			// Base colors and affiliation off of leader if unspecified
			affiliation=aff
			pri_clr=pc
			sec_clr=sc
			ter_clr=tc
			UpdateMembers()
			..()
			loc=locate(1,1,1)
		Del()
			for(var/mob/MM in members)
				members-=MM
				MM.party=null
				MM.UpdateParty()
			for(var/Social/Party_Invite/PI)
				if(PI.party==src)
					del PI
			..()

		proc
			SetLeader(mob/MM)
				if(!(MM in members))
					AddMember(MM)
				leader=MM
				name="[leader]'s party"
				// Shift colors and affiliation here
			AddMember(mob/MM)
				if(!(MM in members))
					//if(MM.party)
					//	MM.party.RemMember(MM)
					for(var/mob/mm in members)
						if(MM.IsEnemy(mm))
							MM.RemEnemy(mm)
						MM.ShareEnemies(mm)
						mm.ShowMarker(MM,"party")
						MM.ShowMarker(mm,"party")
					members+=MM
					MM.party=src
					UpdateMembers()
			RemMember(mob/MM)
				if(MM in members)
					members-=MM
					MM.party=null
					for(var/mob/mm in members)
						mm.RemMarker(MM,"party")
						MM.RemMarker(mm,"party")
					if((leader==MM||!leader)&&members.len>0)
						SetLeader(pick(members))
					if(!members.len||!leader)
						UpdateMembers(MM)
						del src
					UpdateMembers(MM)
				if(members.len==1)
					del src
			Invite(mob/MM)
				var/Social/Party_Invite/PP=locate("PI_[name];[MM.tag]")
				if(PP)
					del PP
					UpdateMembers(MM)
					MM<<"You are no longer invited to [src]."
					return "[MM] is no longer invited to your party."
				else
					new /Social/Party_Invite(src,MM)
					UpdateMembers(MM)
					MM<<"You have been invited to [src]."
					return "[MM] has been invited to your party."

			UpdateMembers(mob/MM)
				for(var/mob/mm in members)
					mm.UpdateParty()
				if(MM)
					MM.UpdateParty()


image/marker
	New(icon/II,atom/LL,IS,lay, DD)
		icon=II
		icon_state=IS
		loc=LL
		layer=LL.layer-1
		invisibility=LL.invisibility
		pixel_y=-4