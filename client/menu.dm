PC/var/list/tmp/select[]=list()
//mob/var/eyecolor="brown"
//mob/var/haircolor="black"
mob/var/hairstyle="1"
mob/var/building
mob/var/tmp/stuck=0
mob/verb/main_menu()
	set category=null
	SaveChar(client.moved)
	client.moved = 0
	client.eye=Locate(9,9,"menu")
	client.screen = new /list()
	client.perspective=MOB_PERSPECTIVE|EDGE_PERSPECTIVE
	var/mob/login/LL=new()
	LL.key=key

HUD/creation
	icon='buttons.dmi'
	selector
		icon_state="selector"
		layer=99
	New_Character
		icon='MenuButtons.dmi'
		layer=101
		icon_state="new"
		pixel_x=16
		Click()
			if(usr:client:numofchars<4)
				usr:client:titlescreen=-1
				var/PC/p=new(Locate(1,1,"characters"))
				p.layer=10
				p.tmpmisc["owner"]=usr.key
				p.name=usr.key
				p.screen_loc="[++usr:client:numofchars+4]:16,2"
				//M.Adjust()
				usr:client:screen+=p
				usr:client:eye=Locate(9,9,"menu")
				if(usr:client:selectedchar)
					usr:client:selectedchar.overlays-=/HUD/creation/selector
				usr:client:selectedchar=p
				usr:client:selectedchar.overlays+=/HUD/creation/selector
				p.key=usr.key
				//M:underlays+=new /icon('buttons.dmi',"square")
			else
				usr<<"You have reached the maximum number of characters allowed (4).  Delete a character or load an existing one."
	Load_Character
		icon='MenuButtons.dmi'
		layer=101
		icon_state="load"
		pixel_x=16
		Click()
			if(usr.client.changing||!usr.client.titlescreen){return 0}

			usr.client.changing=1
			if(usr:client:selectedchar)
				var/onserver=usr:client:selectedchar:IsInUse()
				var/jailcheck=usr:client:selectedchar:misc["JailedBy"]
				if(onserver)
					usr<<"[usr:client:selectedchar] is already in use on another server ([onserver])."
				else if(jailcheck&&!CrimeManager.CheckIfJail(jailcheck))
					usr<<"[usr:client:selectedchar] has been jailed by [jailcheck] and cannot be transferred to this server."
				else
					if(usr:client:titlescreen==-1)
						usr:EndCreation()
					usr:client:titlescreen=0
					for(var/PC/m in usr:client:screen)
						if(m!=usr:client:selectedchar){del m}
					usr:client:selectedchar:overlays-=/HUD/creation/selector
					usr:client:selectedchar:underlays-=new /icon('buttons.dmi',"square")
					usr.client.screen-=usr
					screendtext("version",usr:client)
					usr.Login()
					usr.client.changing=0
			else
				usr<<"You need to select a character to load."
			usr.client.changing=0
	Delete_Character
		icon='MenuButtons.dmi'
		layer=101
		icon_state="delete"
		pixel_x=16
		Click()
			if(usr:client:selectedchar)
				if(usr.client.titlescreen==-1)
					usr.client.titlescreen=2
					winset(usr, "creationwindow", "is-visible=false")
					usr:EndCreation()
					usr.SaveChar()
				var/savefile/SF=GetSaveFile(usr.ckey)
				switch(alert(usr,"Do you really want to delete [usr:client:selectedchar:name]?  Once deleted, a character can by no means be retrieved.","Delete [usr:client:selectedchar:name]?","Yes","No"))
					if("Yes")
						if(usr&&usr:client&&usr:client:selectedchar)
							if(SF)
								SF.dir.Remove("[ckey(usr:client:selectedchar:name)]")
								usr<<"[usr:client:selectedchar:name] has been deleted."
								var/mob/m=usr:client:selectedchar
								usr:client:selectedchar=null
								usr.client.numofchars-=1
								SendSaveFile(SF,usr.ckey)
								var/mob/login/L=new(Locate(1,1,"menu"))
								L.key=usr.key
								del m
					if("No")
						if(usr&&usr:client&&usr:client:selectedchar)
							usr<<"[usr:client:selectedchar:name] was not deleted."

obj/background/name=""
obj/background/creation
	icon='title.png'
	layer=3
PC/proc/Creation()
	loc=Locate(1,1,"characters")
	client.eye=Locate(9,9,"menu")


