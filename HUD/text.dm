proc/screentext(lx,ly,height,side,align,txt,c,tg,lim,ty=/obj/text)
	screendtext(tg,c)
	if(align=="left"&&txt)
		if(!lim) lim=124;var/list/words=text2list(txt)
		var/t;var/num=0;var/n;if(!tg){tg=txt}
		var/obj/textrecord/record=new(c,tg)
		for(var/v in words)
			n=1;t=copytext(v,1,2)
			if((-128+side+(num*6)+(lentext(v)*6))>lim)
				height-=11;num=0;if(t==" "){n+=1;t=copytext(v,n,n+1)}
			if(-128+side+(lentext(v)*6)>lim)
				v=copytext(v,1,((lim+128-side)/6)+1)+"-"+copytext(v,((lim+128-side)/6)+1)
			while(t)
				if(t=="/"&&copytext(v,n+1,n+2)=="/")
					height-=11;num=0;n+=2;t=copytext(v,n,n+1)
				new ty(t,"[lx+4]:[-128+(side+(num*6))],[ly]:[height]",c,record)
				num+=1;n+=1
				if(-128+side+(num*6)>lim)
					height-=11;num=0;if(t==" "){n+=1}
				t=copytext(v,n,n+1)
proc/screendtext(txt,c)
	for(var/obj/textrecord/t in c:screen)
		if(t.tag==txt)
			del t
proc/cleartext(c)
	for(var/obj/textrecord/t in c:screen){del t}
obj/textrecord
	var/list/textobjs[]=list()
	New(c,tg){c:screen+=src;tag=tg}
	Del(){for(var/obj/o in textobjs){del o};..()}
obj/text
	icon='font.dmi';screen_loc="0,0";name="";layer=60
	mouse_opacity=0
	New(is,l,client/c,r)
		icon_state=is;screen_loc=l;c:screen+=src;r:textobjs+=src
	ink
		icon='ink.dmi'

