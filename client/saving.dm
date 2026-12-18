#define SFADDRESS "85.214.78.217"
#define SFPORT 3131
#define TABLENAME "charactertest10"
#define OLDTABLENAME "charactertest8"
#define INUSETABLENAME "inuse1"

var/global/const/SFVERS=18
var/global/savefile/list/SaveFiles[]=list()
var/global/list/pathreplacements[]=list("/OreDressb"="/OreDress", "eyecolor"="sec_clr", "haircolor"="ter_clr")

client/var/numofchars=0
client/var/PC/selectedchar
client/var/titlescreen=1

proc/OldGetSaveFile(ownerkey,forcerenew=0) // [[Phase this out eventually.]]
	var/savefile/SF
	if(!forcerenew&&SaveFiles[ownerkey])
		return SaveFiles[ownerkey]
	CreateTable("CREATE TABLE IF NOT EXISTS [OLDTABLENAME] (ownerkey VARCHAR(50) NOT NULL, savefile MEDIUMTEXT, PRIMARY KEY(ownerkey))")

	var/DBQuery/SQ = mysql.CreateQuery()
	if(istype(SQ,/DBQuery))
		SQ.Execute(SQLFormat_Select(OLDTABLENAME,"*","WHERE ownerkey = '[ownerkey]'"))
		while(SQ.NextRow())
			var/list/column_data = SQ.GetRowData()
			if(column_data["savefile"])
				var/SFT = RC5_Decrypt(column_data["savefile"],"DF31")
				SF = new()
				for(var/vv in pathreplacements)
					SFT = dd_replacetext(SFT,vv,pathreplacements[vv])
				SF.ImportText("/",SFT)
				SaveFiles[ownerkey]=SF
	else
		world.log << SQ
		mysql.dbcon.Connect(mysql.DBI(), mysql.DBUser(), mysql.DBPass())
		world.log << mysql.dbcon.ErrorMsg()
	if(!SF)
		SF=new()
	else
		SendSaveFile(SF,ownerkey)
	return SF

proc/GetSaveFile(ownerkey,forcerenew=0)
	var/savefile/SF
	if(!forcerenew&&SaveFiles[ownerkey])
		return SaveFiles[ownerkey]
	CreateTable("CREATE TABLE IF NOT EXISTS [TABLENAME] (ownerkey VARCHAR(50) NOT NULL, savefile MEDIUMTEXT, PRIMARY KEY(ownerkey))")

	var/DBQuery/SQ = mysql.CreateQuery()
	if(istype(SQ,/DBQuery))
		SQ.Execute(SQLFormat_Select(TABLENAME,"*","WHERE ownerkey = '[ownerkey]'"))
		while(SQ.NextRow())
			var/list/column_data = SQ.GetRowData()
			if(column_data&&column_data["savefile"])
				var/SFT = SQL_Unformat(column_data["savefile"])
				for(var/vv in pathreplacements)
					SFT = dd_replacetext(SFT,vv,pathreplacements[vv])
				SF = new()
				SF.ImportText("/",SFT)
				SaveFiles[ownerkey]=SF
	else
		world.log << SQ
		mysql.dbcon.Connect(mysql.DBI(), mysql.DBUser(), mysql.DBPass())
		world.log << mysql.dbcon.ErrorMsg()
	if(!SF)
		if(OLDTABLENAME!=TABLENAME)
			SF=OldGetSaveFile(ownerkey,forcerenew)
		else
			SF=new()
	return SF

proc/SendSaveFile(savefile/SF, ownerkey)
	if(!mysql)
		mysql = new()
	var/DBQuery/SQ = mysql.CreateQuery()
	if(istype(SQ,/DBQuery))
		var/list/L[] = new /list()
		L["ownerkey"]=ownerkey
		var/SFT
		if(SF)
			SFT=SF.ExportText("/")
			SFT = SQL_Format(SFT)
		L["savefile"]=SFT

		SQ.Execute(SQLFormat_Insert(TABLENAME, L))
	else
		world.log << SQ
		world.log << mysql.dbcon.ErrorMsg()
	SaveFiles[ownerkey]=SF


mob
	var/tmp/tmpdir=2

mob/login
	see_invisible=101
	New(key)
		loc=Locate(1,1,"menu")
		if(key)
			name=key
	Login()
		if(key)
			name=key
		if(client.titlescreen<2)
			client.titlescreen=2
			client.eye=client.mob
			client.Login()
		..()
	Logout()
		..()
		del src


client
	proc/Login()
		numofchars=0
		mouse_pointer_icon='cursor.dmi'
		var/savefile/SaveFile=GetSaveFile(ckey,1)
		//screentext(9,5,-8,135,"left","v.[world.version]",src,"version",198,/obj/text/ink)
		mob.TipText("Welcome!")
		if(SaveFile&&titlescreen>0)
			if(SaveFile["settings"])
				SaveFile["settings"]>>settings
			for(var/v in SaveFile.dir)
				if(v=="settings")
					continue
				var/PC/M
				SaveFile["[v]/mob"]>>M
				if(!M)
					SaveFile.dir.Remove(v)
					SendSaveFile(SaveFile)
					continue
				if(M:vers<SFVERS)
					src<<"[M:name] has been updated."
					M:UpdateVersion()
				else if(M:vers>SFVERS)
					var/mob/login/L=new()
					L.key=key
					src<<"[M:name] was created for a more recent version of the \
					Dream Forge, please tell the host to upgrade the server."
					del M
					continue
				/*if(M:layer>90)
					src<<"Your character ([M]) is illegal and has been deleted."
					var/mob/login/L=new(Locate(1,1,"menu"))
					L.key=key
					del SaveFile
					SendSaveFile(new /savefile(),ckey)
					del M
					return*/
				M.mouse_opacity=2
				eye=Locate(9,9,"menu")
				M.loc=Locate(1,1,"characters")
				M.screen_loc="[++numofchars+4]:16,2"
				M.ownerkey=ckey
				M.tmpmisc["owner"]=key
				M.tmpdir=M.dir
				M.dir=2
				selectedchar=M
				screen+=M
		else
			for(var/PC/M in screen)
				selectedchar=M
		UpdateLabels()
		if(selectedchar)
			selectedchar.overlays+=/HUD/creation/selector
			selectedchar.UpdateStats()
			selectedchar.UpdateSkills()
			selectedchar.UpdateInventory()
			selectedchar.UpdateEquipment()
			selectedchar.UpdatePalette()
			selectedchar.UpdateCrafting()
			selectedchar.UpdateCombat()

client/Del()
	for(var/HUD/h in screen)
		if(istype(h,/HUD/skillgame))
			del h
	cleartext(src)
	if(istype(mob,/PC))
		mob.SaveChar(moved)
		del mob
	return ..()

mob/var/ownerkey
PC/var/vers
mob/proc
	SaveChar(keeploc=1)
		CrimeManager.UnJail(src,misc["JailedBy"],1)
		SaveQuickslots()
		var/savefile/SaveFile = GetSaveFile(ownerkey)
		if(istype(src,/PC)&&status!="creating character")
			SaveFile.cd=".."
			if(client)
				SaveFile["settings"]<<client.settings
			var/tmplayer=layer
			var/tmpinv = invisibility
			var/tmpseeinv = see_invisible
			if(client&&!client.titlescreen)
				var/turf/T=locate(x,y,z)
				if(tmpmisc["sitting"])
					for(var/vv in list(1,2,4,8))
						T=get_step(src,vv)
						if(T)
							if(IsAccessible(T,GetFloor(),))
								break
							else
								T=null
					layer=round(layer)
				if(keeploc)
					if(T)
						misc["savex"]=T.x
						misc["savey"]=T.y
					else
						misc["savex"]=x
						misc["savey"]=y
				else
					misc["savex"]=null
					misc["savey"]=null
				for(var/map/generator/g in world)
					if(g.z==z&&g.tag!="characters"&&!stuck)
						misc["savez"]=g:tag
						break
					else
						misc["savez"]="none"

			SaveFile.cd="/[ckey(name)]/"
			invisibility = initial(invisibility)
			see_invisible = initial(see_invisible)
			SaveFile["mob"]<<src
			//var/txtfile = file("Test.txt")
			//SaveFile.ExportText("/",txtfile)
			layer=tmplayer
			invisibility = tmpinv
			see_invisible = tmpseeinv
			SendSaveFile(SaveFile,ownerkey)
			src<<"<b>Save successful."
	UpdateVersion()
		if(src:vers<17)
			// This revision introduces skin tones; reset race
			src:SetRace(race,subrace)
		if(src:vers < 18)
			// Ahturacht was renamed to Aturacht
			if(subrace == "Ahturach")
				subrace = "Aturach"
		src:vers=SFVERS
	RegisterInUse(servername)
		CreateTable("CREATE TABLE IF NOT EXISTS [INUSETABLENAME] (charactertag VARCHAR(200) NOT NULL, \
				servername VARCHAR(200) NOT NULL, PRIMARY KEY(charactertag))")
		var/DBQuery/SQ = mysql.CreateQuery()
		if(istype(SQ,/DBQuery))
			var/list/L[] = new /list()
			L["charactertag"]=SQL_Format(tag)
			L["servername"]=SQL_Format(servername)
			SQ.Execute(SQLFormat_Insert(INUSETABLENAME, L))
		else
			world.log << SQ
			world.log << mysql.dbcon.ErrorMsg()
	ClearInUse(servername)
		var/DBQuery/SQ = mysql.CreateQuery()
		if(istype(SQ,/DBQuery))
			SQ.Execute(SQLFormat_Delete(INUSETABLENAME,"WHERE charactertag='[SQL_Format(tag)]'"))

	IsInUse()
		var/DBQuery/SQ = mysql.CreateQuery()
		if(istype(SQ,/DBQuery))
			SQ.Execute(SQLFormat_Select(INUSETABLENAME,"*","WHERE charactertag='[SQL_Format(tag)]'"))
			while(SQ.NextRow())
				var/list/Option=SQ.GetRowData()
				if(Option["charactertag"]==SQL_Format(tag))
					return SQL_Unformat(Option["servername"])

proc/ClearAllInUse()
	var/DBQuery/SQ = mysql.CreateQuery()
	if(istype(SQ,/DBQuery))
		SQ.Execute(SQLFormat_Delete(INUSETABLENAME,"WHERE servername='[SQL_Format(world.name)]'"))


proc/CreateTable(txt)
	if(!mysql)
		mysql = new()
	var/DBQuery/DQ = mysql.CreateQuery()
	if(istype(DQ,/DBQuery))
		DQ.Execute("[txt]")
	else
		world.log << DQ
		mysql.dbcon.Connect(mysql.DBI(), mysql.DBUser(), mysql.DBPass())
		world.log << mysql.dbcon.ErrorMsg()

var/global/list/DONTSAVE[]=list("mouse_drag_pointer","icon","overlays","underlays","pixel_x","pixel_y")
atom/movable
	Write(savefile/SF)
		..()
		for(var/vv in DONTSAVE)
			SF.dir.Remove("[vv]")
		if(sourcei=="[initial(icon)]")
			SF.dir.Remove("sourcei")
		/*for(var/vv in vars)
			if(issaved((vars[vv]))&&!(vv in DONTSAVE)&&vars[vv]!=initial(vars[vv]))
				if((vv!="sourcei"||vars[vv]!="[initial(icon)]")&&(!istype(vars[vv],/list)||length(vars[vv])>0))
					SF["[vv]"]<<vars[vv]*/

	Read()
		..()
		if(!sourcei){sourcei="[initial(icon)]"}
		LightInitialize(sourcei)
