var/global/list/charlimits=list("bookpage" = 800, "bookchapter" = 500, "booktitle" = 400, \
	"notetitle" = 800,"notepage" = 800,"notechapter" = 800)
mob/var/tmp/obj/G/readable/Reading
mob/verb
	NextPage()
		if(usr.GetStatusEffect("Knocked Out")) return 0
		if(Reading&&Reading.opento<Reading.pages-1)
			Reading.opento+=2
			Reading.Display(src)
	PrevPage()
		if(usr.GetStatusEffect("Knocked Out")) return 0
		if(Reading&&Reading.opento>1)
			Reading.opento-=2
			Reading.Display(src)
	CloseBook()
		if(Reading)
			Reading.Close(usr)

obj/G/readable
	icon='readables.dmi'
	var
		readtype="book" // of "book" "note" "menu"?
		authortag
		authorname
		tmp/pages=1
		tmp/list/page[50]
		bookmark=0
		tmp/open=0
		tmp/opento=0
		rawcontent
		genre="fiction"
		IDCode

	Move()
		if(..())
			for(var/PC/MM in view(1,loc))
				if(MM.Reading==src)
					Close(MM)
		return ..()
	Del()
		for(var/PC/MM in view(1,loc))
			if(MM.Reading==src)
				Close(MM)
		return ..()


	DblClick()
		..()
		if(istype(usr,/PC)&&((src in usr)||(usr.container&&(src in usr.container))||(usr.cart&&(src in usr.cart))))
			if(usr:Reading&&usr:Reading!=src)
				usr:Reading:Close(usr)
			if(open)
				Close(usr)
			else
				Open(usr)
	proc/Open(mob/MM)
		if(readtype=="note")
			bookmark=1
		open=1
		if(MM.client)
			winset(MM,"R_bookpane","is-visible=false")
			winset(MM,"R_notepane","is-visible=false")
		opento=bookmark
		MM.Reading=src
		Display(MM)
		if(MM.client)
			winset(MM,"R_[readtype]pane","is-visible=true")
	proc/Close(mob/MM)
		if(readtype=="note")
			bookmark=1
		open=0
		MM.Reading=null
		if(MM.client)
			winset(MM,"R_[readtype]pane","is-visible=false")

	proc/Display(mob/M)
		if(readtype=="book")
			if(opento>0)
				var/list/L1=page[opento]
				winset(M,"bookchild","top=R_[L1[1]]panel")
				M<<output(L1[2],"R_[L1[1]]panel.lbltitle")//winset(usr,"[L1[1]]panel.lbltitle","text=[L1[2]]")
				M<<output(L1[3],"R_[L1[1]]panel.lblbody")//winset(usr,"[L1[1]]panel.lblbody","text=[L1[3]]")
				M<<output(opento,"R_[L1[1]]panel.lblnum")//winset(usr,"[L1[1]]panel.lblnum","text=[opento]")
			else
				winset(M,"bookchild","top=R_insidepanel")

			if(opento+1<=pages)
				var/list/L1=page[opento+1]
				winset(M,"bookchild","bottom=R_[L1[1]]paner")
				M<<output(L1[2],"R_[L1[1]]paner.lbltitle")//winset(usr,"[L1[1]]paner.lbltitle","text=[L1[2]]")
				M<<output(L1[3],"R_[L1[1]]paner.lblbody")//winset(usr,"[L1[1]]paner.lblbody","text=[L1[3]]")
				M<<output(opento+1,"R_[L1[1]]paner.lblnum")//winset(usr,"[L1[1]]paner.lblnum","text=[opento]")
			else
				winset(M,"bookchild","bottom=R_insidepaner")
		else if(readtype=="note")
			var/list/L1=page[opento]
			M<<output(L1[2],"R_[readtype]pane.lbltitle")//winset(usr,"[L1[1]]panel.lbltitle","text=[L1[2]]")
			M<<output(L1[3],"R_[readtype]pane.lblbody")//winset(usr,"[L1[1]]panel.lblbody","text=[L1[3]]")
			if(authorname) M<<output("-[authorname]","R_[readtype]pane.lblsig")//winset(usr,"[L1[1]]panel.lblnum","text=[opento]")
			if(pages>1&&opento<pages)
				winset(M,"R_[readtype]pane.butnextpage","is-visible=true")//winset(usr,"[L1[1]]panel.lblnum","text=[opento]")
			else
				winset(M,"R_[readtype]pane.butnextpage","is-visible=false")
			if(pages&&opento>0)
				winset(M,"R_[readtype]pane.butprevpage","is-visible=true")//winset(usr,"[L1[1]]panel.lblnum","text=[opento]")
			else
				winset(M,"R_[readtype]pane.butprevpage","is-visible=false")

	New()
		..()
		BuildBook()
	Read()
		..()
		if(IDCode&&!istype(src,/obj/G/readable/manuscript))
			Load(IDCode)
		BuildBook(,,pages)
	proc/BuildBook(tt,vv=0,ps=0)
		pages=0
		page[50]=new /list()
		if(tt) rawcontent=tt
		var/rawcopy=rawcontent
		// We need to keep rawcontent in-tact, so we are going to tear apart the rawcopy
		var/pagebreak=1
		var/chapter
		while(length(rawcopy))
			//Trim extra whitespace from the beginning
			var/list/PP
			var/kind="page"
			var/title
			pagebreak=1
			if(copytext(rawcopy,pagebreak,pagebreak+2)==";;") // Title found--new title page
				kind="title"
				title = copytext(rawcopy,pagebreak+2,findtext(rawcopy,";;",pagebreak+2))
				pagebreak = findtext(rawcopy,";;",pagebreak+2)+2
			else if(copytext(rawcopy,pagebreak,pagebreak+2)=="{{") // Chapter found--new chapter page
				kind="chapter"
				title = copytext(rawcopy,pagebreak+2,findtext(rawcopy,"}}",pagebreak+2))
				chapter=title
				pagebreak = findtext(rawcopy,"}}",pagebreak+2)+2
			else
				kind="page"
				title=chapter

			rawcopy = copytext(rawcopy,pagebreak)

			pagebreak=0
			pagebreak=findtext(rawcopy,"//")
			var/addtwo=1
			if(!pagebreak||pagebreak>charlimits["[readtype][kind]"])
				addtwo=0
				pagebreak = charlimits["[readtype][kind]"]
				if(length(rawcopy)<charlimits["[readtype][kind]"])
					pagebreak=length(rawcopy)+1
			PP=list(kind,title,copytext(rawcopy,1,pagebreak))
			if(addtwo) pagebreak+=2

			page[++pages]=PP

			rawcopy=copytext(rawcopy,pagebreak)
		if(ps) pages=ps
	proc/SetAuthor(mob/M)
		authortag=M.tag
		authorname=M.name
		UpdateSuffix()
	proc/SetTitle(txt)
		name=txt
		UpdateSuffix()
	proc/SetGenre(txt)
		genre=txt
		UpdateSuffix()
	proc/UpdateSuffix()
		suffix="[genre] by [authorname]"


	book
		readtype="book"
		icon_state="book"
		worth=10

	menu
		readtype="note"
		icon_state="menu"
		New(Loc, map/generator/building)
			if(building)
				name="[building.name]'s menu"
				rawcontent=";;[building.name];;"
				var/list/LL=building:rep["_foods"]
				var/mm=1
				rawcontent+="Foods\n"
				for(var/vv in LL)
					if(mm>=16)
						rawcontent+="//"
						mm=0
					rawcontent+="[vv]"
					for(var/nn=1 to (25-length(vv)-length("[LL[vv]] Torin\s")))
						rawcontent+="."
					rawcontent+="[LL[vv]] Torin\s\n"
					mm++
				if(mm>=16)
					rawcontent+="//"
					mm=0
				LL=building:rep["_beverages"]
				rawcontent+="Drinks\n"
				mm++
				for(var/vv in LL)
					var/def/liquid/ll=locate("liquid_[vv]")
					if(ll)
						if(mm>=16)
							rawcontent+="//"
							mm=0
						rawcontent+="[vv]"
						var/price=ll.value+LL[vv]
						for(var/nn=1 to (25-length(vv)-length("[price] Torin\s")))
							rawcontent+="."
						rawcontent+="[price] Torin\s\n"
						mm++
			BuildBook()
			..()






	/*Menu
		window="small"
		New(M,map/generator/m)
			if(m)
				M<<browse_rsc(new /icon('tan.png'),"tan.png")
				contents="<B><body background=tan.png><big>[m:name]<small>"
				var/list/L=m:rep["_foods"]
				if(L.len) contents+="<BR><BR><U>Foods</U>"
				for(var/t in L)
					M<<browse_rsc(new /icon('foods.dmi',t),"[ckey(t)].png")
					contents+="<BR><IMG SRC=[ckey(t)].png><I>[t] - [L[t]] gp</I>"
				L=m:rep["_beverages"]
				if(L.len) contents+="<BR><BR><U>Drinks</U>"
				for(var/t in L)
					M<<browse_rsc(new /icon('drinks.dmi',"mug[t]"),"[ckey(t)].png")
					contents+="<BR><IMG SRC=[ckey(t)].png><I>[t] - [L[t]] gp</I>"
					*/
