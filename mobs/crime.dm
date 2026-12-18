#define CRIMETABLE "crime3"
#define WANTEDTABLE "wanted3"
def/CrimeManager
	var/list/localcrimes[]=new /list()
	var/mob/list/AlertFor[]=new /list()
	var/crimenum=0
	proc
		AddCrime(mob/offender,crime,against,severity,time)
			if(!offender.tag) return
			CreateTable("CREATE TABLE IF NOT EXISTS [CRIMETABLE] (\
					id INT NOT NULL AUTO_INCREMENT, offendertag VARCHAR(200) NOT NULL, \
					reportertag VARCHAR(200) NOT NULL, crime VARCHAR(500) NOT NULL, \
					against VARCHAR(200), severity INT, time VARCHAR(100) NOT NULL, served INT, \
					PRIMARY KEY(id,offendertag,crime))")
			var/DBQuery/SQ = mysql.CreateQuery()
			if(istype(SQ,/DBQuery))
				var/list/L[] = new /list()
				//L["id"]=0
				L["time"]=time
				L["offendertag"]=SQL_Format(offender.tag)
				L["reportertag"]=SQL_Format("")
				// L["reportertag"]=SQL_Format((reporter)?(reporter.tag):"null")
				L["crime"]=SQL_Format(crime)
				L["against"]=SQL_Format(against)
				L["severity"]=severity
				L["time"]=SQL_Format("[time]")
				L["served"]=0
				SQ.Execute(SQLFormat_Insert(CRIMETABLE, L))
			SQ = mysql.CreateQuery()
			SQ.Execute(SQLFormat_Select(CRIMETABLE,"*","WHERE id=LAST_INSERT_ID()"))
			while(SQ.NextRow())
				var/list/Option=SQ.GetRowData()
				return text2num(Option["id"])
			return 0
		AddAlert(mob/offender)
			if(!(offender in AlertFor))
				RegisterWanted(offender)
				AlertFor.Add(offender)
		RemoveAlert(mob/offender)
			RemoveWanted(offender)
			AlertFor.Remove(offender)
		Report(crimenum,mob/reporter,mob/offender)
			if(!crimenum)
				return
			RegisterCrime(crimenum,reporter,offender)
			if(offender)
				AddAlert(offender)
		RegisterCrime(crimenum,mob/reporter,mob/offender)
			if(!reporter) return null
			var/DBQuery/SQ = mysql.CreateQuery()
			if(istype(SQ,/DBQuery))
				SQ.Execute("UPDATE [CRIMETABLE] SET reportertag='[SQL_Format(reporter.tag)]' [(offender)?"AND offendertag='[SQL_Format(offender.tag)]' ":""]WHERE id=[crimenum] AND reportertag=''")

		GetCrime(mob/offender,mob/reporter,crime,against,severity,time)

		RegisterWanted(mob/offender)
			CreateTable("CREATE TABLE IF NOT EXISTS [WANTEDTABLE] (offendertag VARCHAR(200) NOT NULL, \
					PRIMARY KEY(offendertag))")
			var/DBQuery/SQ = mysql.CreateQuery()
			if(istype(SQ,/DBQuery))
				var/list/L[] = new /list()
				L["offendertag"]=SQL_Format(offender.tag)
				SQ.Execute(SQLFormat_Insert(WANTEDTABLE, L))
			else
				world.log << SQ
				world.log << mysql.dbcon.ErrorMsg()
		RemoveWanted(mob/offender)
			var/DBQuery/SQ = mysql.CreateQuery()
			var/DBQuery/RQ = mysql.CreateQuery()
			if(istype(SQ,/DBQuery))
				RQ.Execute(SQLFormat_Delete(WANTEDTABLE,"WHERE offendertag='[SQL_Format(offender.tag)]'"))
				SQ.Execute("UPDATE [CRIMETABLE] SET served = 1 WHERE offendertag='[SQL_Format(offender.tag)]'")

		GetIfWanted(mob/offender)
			if(!mysql) return 0
			if(offender in AlertFor)
				return 1
			if(!("WantedChecked" in offender.tmpmisc)||!offender.tmpmisc["WantedChecked"])
				var/DBQuery/SQ = mysql.CreateQuery()
				if(istype(SQ,/DBQuery))
					SQ.Execute(SQLFormat_Select(WANTEDTABLE,"*","WHERE offendertag='[SQL_Format(offender.tag)]'"))
					while(SQ.NextRow())
						var/list/Option=SQ.GetRowData()
						if(Option["offendertag"]==SQL_Format(offender.tag))
							AddAlert(offender)
							offender.tmpmisc["WantedChecked"] = 1
							return 1
			offender.tmpmisc["WantedChecked"]=1
			return 0
		GetSeverity(mob/offender)
			var/totalseverity=0
			var/DBQuery/SQ = mysql.CreateQuery()
			SQ.Execute(SQLFormat_Select(CRIMETABLE,"*","WHERE offendertag='[SQL_Format(offender.tag)]' AND reportertag != '' AND served = '0'"))
			while(SQ.NextRow())
				var/list/Option=SQ.GetRowData()
				totalseverity+=text2num(Option["severity"])
			return totalseverity

		GetCriminals(atom/center,range=8)
			var/list/criminals[]=list()
			for(var/mob/Humanoid/MM in ((center)?(range(range,center)):(world)))
				if(GetIfWanted(MM))
					criminals.Add(MM)
			return criminals


		// Jail handling
		Jail(mob/MM,faction,time)
			if(time <= 0) return
			if(MM.cart)
				del MM.cart
			var/map/room/cell/chosencell
			for(var/map/room/cell/cc)
				if(cc.faction==faction&&!cc.InUse)
					chosencell=cc
					break
			if(chosencell)
				MM.misc["JailedBy"] = faction
				MM.misc["JailTime"] = time
				if(MM.client)
					MM.client.cursormode="Interaction"
					MM.client.mouse_pointer_icon='cursor.dmi'
				MM.tmpmisc["JailStart"] = world.time
				MM:loc=chosencell.loc
				MM:dir=chosencell.dir
				MM:layer=chosencell.layer
				MM.pixel_x = 0
				MM.pixel_y = 0
				MM:invisibility=chosencell.invisibility
				MM:see_invisible=MM:invisibility+0.1 // What's with the 0.1?
				MM:SetMap()
				MM << "You have been jailed by the [faction] for [round(time/600,1)] minutes."
				chosencell.InUse = MM
				spawn(time)
					if(MM)
						UnJail(MM,faction)

		UnJail(mob/MM,faction,loggingout=0)
			for(var/map/room/cell/cc)
				if(cc.InUse==MM)
					cc.InUse = null
					if(!loggingout)
						for(var/map/room/exit/ee)
							if(ee.faction==faction)
								MM:loc=ee.loc
								MM:dir=ee.dir
								MM:layer=ee.layer
								MM:invisibility=ee.invisibility
								MM:see_invisible=MM:invisibility+0.1 // What's with the 0.1?
								MM:SetMap()
								MM.misc["JailedBy"] = null
								MM.misc["JailTime"] = 0
								break
					else
						MM.misc["JailTime"] -= (world.time-MM.tmpmisc["JailStart"])
						if(MM.misc["JailTime"]<0)
							MM.misc["JailedBy"] = null
							MM.misc["JailTime"] = 0
					break
		CheckIfJail(faction)
			for(var/map/room/cell/cc)
				if(cc.faction==faction)
					return 1
			return 0
		Fine(mob/MM,amount)
			var/obj/G/gold/GG = (locate(/obj/G/gold) in MM.contents)
			amount=round(amount)
			if(!GG||amount<=0)
				return 0
			if(amount >= GG.amount)
				MM << "You have been fined [GG.amount] Torin\s."
				amount = GG.amount
				del GG
				MM.UpdateInventory()
				return amount
			else
				GG.amount-=amount
				MM << "You have been fined [amount] Torin\s."
				GG.Update_Suffix()
				MM.UpdateInventory()
				return amount

mob/proc/WitnessCrime(crimenum,offender)
	if(istype(src,/NPC))
		if(!(enemies.len))
			src:phrase("Crime Report",offender,1,1)
		CrimeManager.Report(crimenum,src,offender)
	else
		crimes.Add(crimenum)


map/room/cell
	layer=4
	var/mob/InUse
	var/faction

map/room/exit
	layer=4
	var/faction

