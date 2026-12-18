#define TABLENAME "books14"
#define RATINGSTABLE "bookratings14"

proc/SQL_Format(text)
	text=dd_replaceText(text,"'","\\'")
	text=dd_replaceText(text,"\\\"","%quote")
	return dd_replaceText(text,"\\n","%endl")
proc/SQL_Unformat(text)
	text=dd_replaceText(text,"\\'","'")
	text=dd_replaceText(text,"%quote","\\\"")
	return dd_replaceText(text,"%endl","\\n")

obj/G/readable/manuscript
	name="blank manuscript"
	icon_state="manuscript"
	worth=0

	verb/Edit()
		set src in usr.contents
		if(usr.GetStatusEffect("Knocked Out")) return 0
		rawcontent=input("Edit contents for this book's manuscript below:","Book Manuscript",rawcontent) as message
		SetTitle("[input("Enter a title for this book:","Book's Name",copytext(name,1,findtext(name,"manuscript")-1))] manuscript")
		SetGenre(input("Select this book's genre: ","Book's Genre",genre) in list("Biography",\
			"Children's","Fiction","History","Metaphysics","Non-fiction","Play","Poetry","Religion","Self-help","Other"))
		SetAuthor(usr)
		BuildBook(,1)
		var/numpages=10+(5*usr.getSkillLevel("Authorship"))
		if(pages>numpages)
			usr<<"Your manuscript is [pages] pages long--[pages-numpages] page\s too long for \
				a publisher to consider it, with your reputation.  It will be truncated if \
				published, but the manuscript itself will not lose any content."
			pages=numpages
	verb/Publish()
		// Limit how many poor quality books they may publish at a time
		set src in usr.contents
		if(usr.GetStatusEffect("Knocked Out")) return 0
		if(rawcontent&&authortag)
			if(!IDCode||text2num(IDCode)>99999)
				var/obj/G/readable/book/unofficial/Exists
				var/nn=0
				do
					nn++
					IDCode = "[rand(10000,99999)]"
					if(Exists) del Exists
					Exists=new(locate(1,1,1),IDCode,,,,,,)
					sleep(1)
				while(Exists&&nn<6)
				del Exists
			name=copytext(name,1,findtext(name,"manuscript")-1)
			var/obj/G/readable/book/unofficial/Exists=new(locate(1,1,1),IDCode,,,,,,)
			if(!Exists)
				usr.incSkill("Authorship",10*pages) // Revert to around 10*pages
			else
				del Exists
			Save()
			name="[name] manuscript"
			usr<<"Your book has been published, but is now awaiting peer review."
	verb/Retract()
		set src in usr.contents
		if(usr.GetStatusEffect("Knocked Out")) return 0
		if(!IDCode) return 0
		var/obj/G/readable/book/unofficial/Exists=new(locate(1,1,1),IDCode,,,,,,)
		if(Exists)
			var/DBQuery/SQ = mysql.CreateQuery()
			usr.incSkill("Authorship",-10*Exists.pages)
			if(istype(SQ,/DBQuery))
				usr<<"This book has been retracted."
				SQ.Execute(SQLFormat_Delete(TABLENAME,"WHERE IDCode='[Exists.IDCode]'"))
				SQ.Execute(SQLFormat_Delete(RATINGSTABLE,"WHERE IDCode='[Exists.IDCode]'"))
				IDCode=0
			del Exists


obj/G/readable/book/unofficial
	//tmp/rawcontent
	var/tmp/legit=0
	Write()
		var/tmp/rawstuff=rawcontent
		rawcontent=initial(rawcontent)
		..()
		rawcontent=rawstuff
	//(src,,title,author,null,((genres.len)?(pick(genres)):(null)),minscore,negscore)
	New(Loc,ID,title,author,authortag,gen,minscore,negscore)
		..()
		legit=Load(ID,title,author,authortag,gen,minscore,negscore) // Later on may want to be able to load only from chosen author or title
		if(!legit)
			del src
	verb/Approve()
		set src in usr.contents
		if(usr.GetStatusEffect("Knocked Out")) return 0
		if(authortag!=usr.tag)
			usr<<"Your rating has been submitted."
			if(SubmitBookRating(usr.tag,IDCode,2*(usr.getSkillLevel("Authorship")+1)))
				usr.misc["booksrated"]++
				usr.incSkill("Authorship",5) // Revert to around 10*pages
				if(usr.misc["booksrated"]>=25)
					setMedal("Literary Critic",,usr)
		else
			usr<<"You cannot rate your own works."

	verb/Disapprove()
		set src in usr.contents
		if(usr.GetStatusEffect("Knocked Out")) return 0
		if(authortag!=usr.tag)
			usr<<"Your rating has been submitted."
			if(SubmitBookRating(usr.tag,IDCode,-2*(usr.getSkillLevel("Authorship")+1)))
				usr.misc["booksrated"]++
				usr.incSkill("Authorship",5) // Revert to around 10*pages
				if(usr.misc["booksrated"]>=25)
					setMedal("Literary Critic",,usr)
		else
			usr<<"You cannot rate your own works."

obj/G/readable
	proc/Save()
		CreateTable("CREATE TABLE IF NOT EXISTS [TABLENAME] (IDCode VARCHAR(20) NOT NULL, \
				authortag VARCHAR(200) NOT NULL, title VARCHAR(500) NOT NULL, \
				genre VARCHAR(200), rawcontent MEDIUMTEXT, pages INT, \
				rating TINYINT DEFAULT 0, \
				authorname VARCHAR(200), PRIMARY KEY(IDCode))")
		var/DBQuery/SQ = mysql.CreateQuery()
		if(istype(SQ,/DBQuery))
			var/list/L[] = new /list()
			L["IDCode"]=IDCode
			L["authortag"]=SQL_Format(authortag)
			L["title"]=SQL_Format(name)
			L["genre"]=SQL_Format(genre)
			L["rawcontent"]=SQL_Format(rawcontent)
			L["authorname"]=SQL_Format(authorname)
			L["rating"]=GetBookRating(IDCode)
			L["pages"]=pages
			SQ.Execute(SQLFormat_Insert(TABLENAME, L))
			//SQ.Execute(SQLFormat_Select(TABLENAME,"*"))//,(LL.len?(LL):(null))))
		else
			world.log << SQ
			world.log << mysql.dbcon.ErrorMsg()

	proc/Load(ID,title,auth,authtag,gen,minrating=-1000,less=0) // Later on may want to be able to load only from chosen author or title
		// I'm not certain whether I need the above lines anymore
		CreateTable("CREATE TABLE IF NOT EXISTS [TABLENAME] (IDCode VARCHAR(20) NOT NULL, \
				authortag VARCHAR(200) NOT NULL, title VARCHAR(500) NOT NULL, \
				genre VARCHAR(200), rawcontent MEDIUMTEXT, pages INT, \
				rating TINYINT DEFAULT 0, \
				authorname VARCHAR(200), PRIMARY KEY(IDCode))")
		var/DBQuery/SQ = mysql.CreateQuery()
		var/list/choices=list()
		var/chosen
		if(istype(SQ,/DBQuery))
			var/where="rating[less?"<":">="][minrating]"
			if(ID)
				where+=" AND IDCode='[ID]'"
			if(title)
				where+=" AND title='[SQL_Format(title)]'"
			if(auth)
				where+=" AND authorname='[SQL_Format(auth)]'"
			if(authtag)
				where+=" AND authortag='[SQL_Format(authtag)]'"
			if(gen)
				where+="[where?" AND":null] genre='[SQL_Format(gen)]'"
			SQ.Execute(SQLFormat_Select(TABLENAME,"*","WHERE [where]"))
			var/nn=0
			while(SQ.NextRow())
				var/list/Option=SQ.GetRowData()
				nn++
				choices["[nn]"]=new /list("IDCode"="","authortag"="","title"="","genre"="",\
					"rawcontent"="","authorname"="","pages"=0)

				choices["[nn]"]["IDCode"]=Option["IDCode"]
				choices["[nn]"]["authortag"]=SQL_Unformat(Option["authortag"])
				choices["[nn]"]["title"]=SQL_Unformat(Option["title"])
				choices["[nn]"]["genre"]=SQL_Unformat(Option["genre"])
				choices["[nn]"]["rawcontent"]=SQL_Unformat(Option["rawcontent"])
				choices["[nn]"]["authorname"]=SQL_Unformat(Option["authorname"])
				choices["[nn]"]["pages"]=Option["pages"]
			if(choices.len>0)
				chosen=pick(choices)
		else
			world.log << SQ
			world.log << mysql.dbcon.ErrorMsg()
		if(chosen&&istype(choices,/list))
			IDCode=choices[chosen]["IDCode"]
			authortag=choices[chosen]["authortag"]
			authorname=choices[chosen]["authorname"]
			name=choices[chosen]["title"]
			rawcontent=choices[chosen]["rawcontent"]
			genre=choices[chosen]["genre"]
			pages=choices[chosen]["pages"]
			//if(!name||!authorname)
			//	SQ.Execute(SQLFormat_Delete(TABLENAME,"WHERE IDCode='[IDCode]'"))
			//	SQ.Execute(SQLFormat_Delete(RATINGSTABLE,"WHERE IDCode='[IDCode]'"))

			BuildBook()
			UpdateSuffix()
			return 1
		else
			return 0



proc/GetBookRating(IDCode)
	if(!IDCode) return 0
	var/DBQuery/SQ = mysql.CreateQuery()
	if(istype(SQ,/DBQuery))
		SQ.Execute(SQLFormat_Select(TABLENAME,"*","WHERE IDCode='[IDCode]'"))
		while(SQ.NextRow())
			var/list/Data=SQ.GetRowData()
			return text2num(Data["rating"])


proc/SubmitBookRating(rater,IDCode,rating)
	if(!IDCode) return 0
	var/ret=1
	var/old=0
	var/dec=0
	CreateTable("CREATE TABLE IF NOT EXISTS [RATINGSTABLE] (ratertag VARCHAR(200) NOT NULL, \
			IDCode VARCHAR(20) NOT NULL, \
			rating TINYINT, PRIMARY KEY(ratertag, IDCode))")
	var/DBQuery/SQ = mysql.CreateQuery()
	if(istype(SQ,/DBQuery))
		SQ.Execute(SQLFormat_Select(RATINGSTABLE,"*","WHERE IDCode='[IDCode]' AND ratertag='[rater]'"))
		if(SQ.NextRow())
			var/list/Data=SQ.GetRowData()
			dec=text2num(Data["rating"])
			ret=0
		old=GetBookRating(IDCode)

		var/list/L[]=list("IDCode"=IDCode,"ratertag"=SQL_Format(rater),"rating"=rating)
		SQ.Execute(SQLFormat_Insert(RATINGSTABLE,L))
		SQ.Execute("UPDATE [TABLENAME] SET rating=[old+rating-dec] WHERE IDCode='[IDCode]'")
	else
		world.log << SQ
		world.log << mysql.dbcon.ErrorMsg()
		ret=0
	if(rating<0&&GetBookRating(IDCode)<=-15)
		SQ = mysql.CreateQuery()
		SQ.Execute(SQLFormat_Delete(TABLENAME,"WHERE IDCode='[IDCode]'"))
		SQ.Execute(SQLFormat_Delete(RATINGSTABLE,"WHERE IDCode='[IDCode]'"))
	return ret


NPC/librarian
	GP=100
	job="librarian"
	trader=2 //0 = no trade at all; 1 = trade (personal stuff), 2 = store (business inventory)
	value=list(/obj/G/readable/book)
	New()
		..()
		tmpmisc["onduty"]=1




