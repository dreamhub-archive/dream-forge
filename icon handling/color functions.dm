var/global/list/colorsyns=list(
	"light gray"="silver",\
	"light sea green"="cyan",\
	"platinum blond"="light yellow",\
	"platinum blonde"="light yellow",\
	"blond"="yellow",\
	"blonde"="yellow",\
	"dirty blond"="dark yellow",\
	"dirty blonde"="dark yellow",\
	"light brunette"="light brown",\
	"brunette"="brown",\
	"dark brunette"="dark brown",\
	"pink"="light muted red",\
	"none"="black"\
	)
proc/SetColorSyn(alias,color)
	colorsyns[alias] = color
	for(var/atom/movable/AA in world)
		if(AA.pri_clr == alias || AA.sec_clr == alias || AA.ter_clr == alias)
			AA.ReSwapColors()

var/global/list/rgbs=list(\
	"white"=rgb(255,255,255),"black"=rgb(75,75,75),\
	"none"=rgb(75,75,75),\
	""=rgb(75,75,75),\
	"red"=rgb(200,0,0),"yellow"=rgb(255,255,0),\
	"orange"=rgb(225,125,0),"blue"=rgb(0,0,255),"green"=rgb(0,200,0),\
	"purple"=rgb(175,0,175),"gray"=rgb(150,150,150)\
	)
var/global/list/Colors=list()
var/global/list/colors=list(\
	"white","black","bugged",
	"gray","silver","dark gray","gray",/*4*/\
	"orange","light orange","dark orange","orange",/*8*/\
	"muted orange","light muted orange","dark muted orange","muted orange",/*12*/\
	"purple","light purple","dark purple","purple",/*16*/\
	"muted purple","light muted purple","dark muted purple","muted purple",/*20*/\
	"rose","light rose","dark rose","rose",/*24*/\
	"muted rose","light muted rose","dark muted rose","muted rose",/*28*/\
	"green","light green","dark green","green",/*32*/\
	"muted green","light muted green","dark muted green","muted green",/*36*/\
	"moss","light moss","dark moss","moss",/*40*/\
	"muted moss","light muted moss","dark muted moss","muted moss",/*44*/\

	"veridian","light veridian","dark veridian","veridian",/*48*/\
	"muted veridian","light muted veridian","dark muted veridian","muted veridian",/*52*/\

	"umber","light umber","dark umber","umber",/*56*/\
	"muted umber","light muted umber","dark muted umber","muted umber",/*60*/\
	"red","light red","dark red","red",/*64*/\
	"muted red","light muted red","dark muted red","muted red",/*68*/\
	"salamander","light salamander","dark salamander","salamander",/*72*/\
	"muted salamander","light muted salamander","dark muted salamander","muted salamander",/*76*/\
	"crimson","light crimson","dark crimson","crimson",/*80*/\
	"muted crimson","light muted crimson","dark muted crimson","muted crimson",/*84*/\
	"scarlet","light scarlet","dark scarlet","scarlet",/*88*/\
	"muted scarlet","light muted scarlet","dark muted scarlet","muted scarlet",/*92*/\
	"olive","light olive","dark olive","olive",/*96*/\
	"muted olive","light muted olive","dark muted olive","muted olive",/*100*/\
	"ochre","light ochre","dark ochre","ochre",/*104*/\
	"muted ochre","light muted ochre","dark muted ochre","muted ochre",/*108*/\
	"maroon","light maroon","dark maroon","maroon",/*112*/\
	"muted maroon","light muted maroon","dark muted maroon","muted maroon",/*116*/\
	"rust","light rust","dark rust","rust",/*120*/\
	"muted rust","light muted rust","dark muted rust","muted rust",/*124*/\
	"yellow","light yellow","dark yellow","yellow",/*128*/\
	"muted yellow","light muted yellow","dark muted yellow","muted yellow",/*132*/\
	"gold","light gold","dark gold","gold",/*136*/\
	"muted gold","light muted gold","dark muted gold","muted gold",/*140*/\
	"sienna","light sienna","dark sienna","sienna",/*144*/\
	"muted sienna","light muted sienna","dark muted sienna","muted sienna",/*148*/\
	"bronze","light bronze","dark bronze","bronze",/*152*/\
	"muted bronze","light muted bronze","dark muted bronze","muted bronze",/*156*/\
	"lime","light lime","dark lime","lime",/*160*/\
	"muted lime","light muted lime","dark muted lime","muted lime",/*164*/\
	"pear","light pear","dark pear","pear",/*168*/\
	"muted pear","light muted pear","dark muted pear","muted pear",/*172*/\
	"khaki","light khaki","dark khaki","khaki",/*176=128+32+16*/\
	"muted khaki","light muted khaki","dark muted khaki","muted khaki",/*180*/\
	"amber","light amber","dark amber","amber",/*184=128+32+16+8*/\
	"muted amber","light muted amber","dark muted amber","muted amber",/*188*/\
	"orange","light orange","dark orange","orange",/*192*/\
	"muted orange","light muted orange","dark muted orange","muted orange",/*52*/\

	,,,,,,,,\
	,,,,,,,,\
	,,,,,,,,\
	,,,,,,,,\
	,,,,,,,,\
	,,,,,,,,\
	,,,,,,,,\

	"blue","light blue","dark blue","blue",/*256*/\
	"muted blue","light muted blue","dark muted blue","muted blue",/*260*/\
	"eggplant","light eggplant","dark eggplant","eggplant",/*264*/\
	"muted eggplant","light muted eggplant","dark muted eggplant","muted eggplant",/*268*/\
	"indigo","light indigo","dark indigo","indigo",/*272*/\
	"muted indigo","light muted indigo","dark muted indigo","muted indigo",/*276*/\
	"fuchsia","light fuchsia","dark fuchsia","fuchsia",/*280*/\
	"muted fuchsia","light muted fuchsia","dark muted fuchsia","muted fuchsia",/*284*/\
	"turquoise","cyan","dark turquoise","turquoise",/*288*/\
	"muted turquoise","light muted turquoise","dark muted turquoise","muted turquoise",/*292*/\
	"sepia","light sepia","dark sepia","sepia",/*296*/\
	"muted sepia","light muted sepia","dark muted sepia","muted sepia",/*300*/\
	"midnight","light midnight","dark midnight","midnight",/*304*/\
	"muted midnight","light muted midnight","dark muted midnight","muted midnight",/*308*/\
	"brown","light brown","dark brown","brown",/*312*/\
	"muted brown","light muted brown","dark muted brown","muted brown",/*316*/\
	"purple","light purple","dark purple","purple",/*320*/\
	"muted purple","light muted purple","dark muted purple","muted purple",/*324*/\
	,,,,,,,,\
	,,,,,,,,\
	,,,,,,,,\
	,,,,,,,,\
	,,,,,,,,\
	,,,,,,,,\
	,,,,,,,,\
	"green","light green","dark green","green","green"/*384 this isn't spaced out yet*/,,,,\
	"muted green","light muted green","dark muted green","muted green","muted green"/*388 this isn't spaced out yet*/,,,,\
	)

atom/var/tmp/transtype
atom/var/tmp/totranstype
var/global/list/shades[]=list()

proc/swapcolors(icon/II,FirstColor="black", SecondColor="black", ThirdColor="black",totrans)
	if(FirstColor in colorsyns)
		FirstColor=colorsyns[FirstColor]
	FirstColor=BuildColor(FirstColor)
	if(SecondColor in colorsyns)
		SecondColor=colorsyns[SecondColor]
	SecondColor=BuildColor(SecondColor)
	if(ThirdColor in colorsyns)
		ThirdColor=colorsyns[ThirdColor]
	ThirdColor=BuildColor(ThirdColor)
	var/icon/ii = icon(II)
	ii.MapColors("[FirstColor]","[SecondColor]","[ThirdColor]")
	return ii

proc
	hex2num2(txt)
		.=0
		for(var/i=1,i<=length(txt),++i)
			var/ch=text2ascii(txt,i)
			if(ch>=48 && ch<58) .+=ch-48
			else if(ch>=65 && ch<=70) .+=ch-55
			else if(ch>=97 && ch<=102) .+=ch-87
			else return
			.*=16

	// This version builds down
	/*BuildColor(c)
		var/n=colors.Find(c)
		if(n==3) n=4
		var/I
		if(rgbs[c])
			I=rgbs[c]
		else if(c in colors)
			var/v=256
			var/list/Totals[]=list(0,0,0)
			var/nn=0
			while(v>=1)
				// Use lowest value for this color for best results.
				var/d=colors.Find(colors[v])
				world.log<<"[c];vcxnbv[v];[n];[d]"
				if((n&d)==d)
					world.log<<"[c];fdsahtrehtrehte[v];[d];[rgbs[colors[d]]]"
					Totals=GetColor(Totals,rgbs[colors[d]])
					n-=d
					nn++
				v=v/2
			if(nn>0)
				world.log<<"[c];[Totals[1]],[Totals[2]],[Totals[3]],[nn]"
				I=rgb(round(Totals[1]/nn),round(Totals[2]/nn),round(Totals[3]/nn))
			else
				I=rgb(75,75,75)
			rgbs[c]=I
		else
			I=rgb(75,75,75)
		return I
	GetColor(startlist,c1)
		startlist[1]+=hex2num2(copytext(c1,2,3))
		startlist[2]+=hex2num2(copytext(c1,4,5))
		startlist[3]+=hex2num2(copytext(c1,6,7))
		return startlist
	BlendColors(c1,c2)
		if(c1==c2)
			return c1
		var
			r1=hex2num2(copytext(c1,2,3))
			r2=hex2num2(copytext(c2,2,3))
			g1=hex2num2(copytext(c1,4,5))
			g2=hex2num2(copytext(c2,4,5))
			b1=hex2num2(copytext(c1,6,7))
			b2=hex2num2(copytext(c2,6,7))
		r1=(r1+r2)/2
		g1=(g1+g2)/2
		b1=(b1+b2)/2
		if("[c1]"=="#ffffff")
			/*r1=(r2*(1+((r2)/(r2+g2+b2))))+60
			g1=(g2*(1+((g2)/(r2+g2+b2))))+60
			b1=(b2*(1+((b2)/(r2+g2+b2))))+60*/
			r1*=(0.7+((r2)/(r2+g2+b2)))
			g1*=(0.7+((g2)/(r2+g2+b2)))
			b1*=(0.7+((b2)/(r2+g2+b2)))
			/*r1=(r2*(1+((r2)/(r2+g2+b2))))
			g1=(g2*(1+((g2)/(r2+g2+b2))))
			b1=(b2*(1+((b2)/(r2+g2+b2))))
			if(r2>200)
				g1+=(r2-200)/2
				b1+=(r2-200)/2
			if(g1>200)
				r1+=(g2-200)/2
				b1+=(g2-200)/2
			if(b1>200)
				g1+=(b2-200)/2
				r1+=(b2-200)/2*/
		return rgb(round(r1),round(g1),round(b1))*/

	BuildColor(c)
		var/n=colors.Find(c)
		if(n==3) n=4
		var/I
		if(rgbs[c])
			I=rgbs[c]
		else if(c in colors)
			var/v=n-1
			while(v>0)
				if(colors[v])
					// Use lowest value for this color for best results.
					var/d=colors.Find(colors[v])
					if((n&d)==d)
						var/i=BuildColor(colors[d])
						if(!I)
							I=i
						if(i)
							I=BlendColors(i,I)
						else
							return null
						n-=d
				v--
			rgbs[c]=I
		else
			I=rgb(75,75,75)
		return I
	BlendColors(c1,c2)
		if(c1==c2)
			return c1
		var
			r1=hex2num2(copytext(c1,2,3))
			r2=hex2num2(copytext(c2,2,3))
			g1=hex2num2(copytext(c1,4,5))
			g2=hex2num2(copytext(c2,4,5))
			b1=hex2num2(copytext(c1,6,7))
			b2=hex2num2(copytext(c2,6,7))
		r1=(r1+r2)/2
		g1=(g1+g2)/2
		b1=(b1+b2)/2
		if("[c1]"=="#ffffff")
			/*r1=(r2*(1+((r2)/(r2+g2+b2))))+60
			g1=(g2*(1+((g2)/(r2+g2+b2))))+60
			b1=(b2*(1+((b2)/(r2+g2+b2))))+60*/
			r1*=(0.7+((r2)/(r2+g2+b2)))
			g1*=(0.7+((g2)/(r2+g2+b2)))
			b1*=(0.7+((b2)/(r2+g2+b2)))
			/*r1=(r2*(1+((r2)/(r2+g2+b2))))
			g1=(g2*(1+((g2)/(r2+g2+b2))))
			b1=(b2*(1+((b2)/(r2+g2+b2))))
			if(r2>200)
				g1+=(r2-200)/2
				b1+=(r2-200)/2
			if(g1>200)
				r1+=(g2-200)/2
				b1+=(g2-200)/2
			if(b1>200)
				g1+=(b2-200)/2
				r1+=(b2-200)/2*/
		return rgb(round(r1),round(g1),round(b1))

