//var/Time="Initializing day/night cycle."
var/TimeNum
#define DAWN "1"
#define EMORN "2"
#define MMORN "3"
#define LMORN "4"
#define NOON "5"
#define EAFT "6"
#define MAFT "7"
#define LAFT "8"
#define EVEN "9"
#define EENITE "10"
#define MENITE "11"
#define LENITE "12"
#define MIDN "13"
#define ELNITE "14"
#define MLNITE "15"
#define LLNITE "16"
#define GAME_HOUR 3000 // 3000 This is 6000 for 10 minutes to equal one in-game hour; set to 5 right now
#define LIGHTNING_ENABLED 10 // Set to the probability; 0 means off

var/list/times=list(
	DAWN=1,EMORN=1,MMORN=2,LMORN=2,NOON=1,EAFT=1,MAFT=2,LAFT=2,EVEN=2,\
	EENITE=1,MENITE=1,LENITE=2,MIDN=1,ELNITE=2,MLNITE=2,LLNITE=1)

var/global/obj/TimeWeatherControl/TimeWeatherControl
#define cloudlist list("clear","cloudy","overcast")
var/global/list/rainlist=list("sprinkle","drizzle","shower","rain","downpour")
#define snowlist list("flakes","flurry","snow","blizzard","white out")
#define foglist list("light fog","medium fog","heavy fog")
#define dustlist list("light dust storm","medium dust storm","heavy dust storm")
var/global/sunoffset=0


obj/TimeWeatherControl
	var/time
	var/day=1
	var/timewait=0
	var/weatherwait=0
	var/weather="clear"
	var/cloudinc=0
	var/list/cast[]=list("morning","mid-day","evening","night")
	invisibility=101
	New()
		GameController.AddReceiver(src)
		var/num=4
		var/N=3
		while(N) // [[ Check out this crap...I don't think this is supposed to be happening anymore? ]]
			var/icon/I
			num=4
			while(num>=-3)
				if(N==1||N==2){I=new('clouds.png')}
				//else if(N==2){I=new('overcast.png')}
				else if(N==3){I=new('sky.dmi')}
				if(num==4){I.Blend(rgb(15,15,15),ICON_ADD)}
				else if(num==2){I.Blend(rgb(15,15,15),ICON_SUBTRACT)}
				else if(num==1){I.Blend(rgb(20,50,30),ICON_SUBTRACT)}
				else if(num==0){I.Blend(rgb(30,75,45),ICON_SUBTRACT)}
				else if(num==-1){I.Blend(rgb(75,100,75),ICON_SUBTRACT)}
				else if(num==-2){I.Blend(rgb(130,175,110),ICON_SUBTRACT)}
				else if(num==-3){I.Blend(rgb(200,225,150),ICON_SUBTRACT)}
				if(N==1){iconlist["clouds[num]"]=I}
				else if(N==2){iconlist["overcast[num]"]=I}
				else if(N==3){iconlist["sky[num]"]=I}
				num--
			N--
		Changeweather("clear")
	EventCycle(world_time)
		if(world_time>timewait)
			if(time==text2num(times[times.len])||!time)
				time=text2num(times[1])
				day++
				var/num=1
				var/list/l[]=forecast.Copy()
				while(num<=4)
					l=forecast["[cast[num]]"]
					if(l)
						cast["[cast[num]]"]=pickweight(forecast["[cast[num]]"])
					num++
				for(var/obj/plant/pp)
					pp.Grow()
			else
				time=text2num(times[times.Find("[time]")+1])
			Changetime(time)
			timewait+=GAME_HOUR*times["[time]"]
			if(time in list(1,2,3))
				weather=cast["morning"]
			else if(time in list(4,5,6))
				weather=cast["mid-day"]
			else if(time in list(7,8,9))
				weather=cast["evening"]
			else
				weather=cast["night"]
			cloudinc++;if(cloudinc>=15){cloudinc=0}
			weatherwait=world_time+50 //extra delay to make things easier?
		if(world_time>weatherwait)
			if(Weather!=weather)
				var/n
				if(Weather=="cloudy"&&weather=="clear")
					Weather="clear"
					weatherwait=world_time+rand((GAME_HOUR/10),GAME_HOUR)
					return
				else if(Weather=="clear"&&weather=="cloudy")
					Weather="cloudy"
					weatherwait=world_time+rand((GAME_HOUR/10),GAME_HOUR)
					return
				else if(Weather=="cloudy"&&weather=="overcast")
					Weather="overcast"
					weatherwait=world_time+rand((GAME_HOUR/10),GAME_HOUR)
					return
				else if(Weather=="overcast"&&weather=="cloudy")
					Weather="cloudy"
					weatherwait=world_time+rand((GAME_HOUR/10),GAME_HOUR)
					return
				for(n=1,n<5,n++)
					var/list/l[]=list()
					if(n==1){l=rainlist}
					else if(n==2){l=snowlist}
					else if(n==3){l=foglist}
					else if(n==4){l=dustlist}
					if(Weather in l)
						if(!l.Find(weather))
							if(l.Find(Weather)==1)
								Changeweather("overcast")
							else
								Changeweather(l[(l.Find(Weather)-1)])
							weatherwait=world_time+rand(10,GAME_HOUR)
							return
						else
							if(l.Find(Weather)<l.Find(weather))
								Changeweather(l[(l.Find(Weather)+1)])
							else if(l.Find(Weather)<l.Find(weather))
								Changeweather(l[(l.Find(Weather)-1)])
							weatherwait=world_time+rand(10,GAME_HOUR)
							return
					else if(Weather=="overcast"&&weather in l)
						Changeweather(l[1])
						weatherwait=world_time+rand((GAME_HOUR/10),GAME_HOUR)
						return
					else if(Weather=="cloudy"&&weather in l)
						Changeweather("overcast")
						weatherwait=world_time+rand((GAME_HOUR/10),GAME_HOUR)
						return
					else if(Weather=="clear"&&weather in l)
						Changeweather("cloudy")
						weatherwait=world_time+rand((GAME_HOUR/10),GAME_HOUR)
						return
				Changeweather(weather)
				weatherwait=world_time+rand((GAME_HOUR/10),GAME_HOUR)
				return
		if(LIGHTNING_ENABLED&&!(world_time%100)&&rainlist.Find(Weather)>3)
			var/nn=rainlist.Find(Weather)
			if(prob(LIGHTNING_ENABLED+10*nn))
				Lightning()
	proc/Lightning()
		var/obj/weather/flash/F=new()
		for(var/PC/PC in world)
			if(PC.z in exteriors)
				spawn()
					PC.client.screen+=F
					spawn(5)
					PC.client.screen-=F


proc/Changetime(num)
	var/n=0
	TimeNum=num
	var/HUD/DM = BackgroundControl.element["daymarker"]
	if(num >9)
		DM = BackgroundControl.element["nightmarker"]
	switch(num)
		if(1){DM.name="The sun peeks over the horizon.";n=4;sunoffset=18;Shade=0}
		if(2){DM.name="The sun clears the horizon.";n=5;sunoffset=16;Shade=1}
		if(3){DM.name="The sun gains height.";n=6;sunoffset=13;Shade=2}
		if(4){DM.name="The sun nears its peak.";n=7;sunoffset=10;Shade=3}
		if(5){DM.name="The sun reaches its pinnacle.";n=8;sunoffset=7;Shade=4} //n=5
		if(6){DM.name="The sun begins its descent.";n=7;sunoffset=4;Shade=3}
		if(7){DM.name="The sun plummets toward the horizon.";n=6;sunoffset=1;Shade=2}
		if(8){DM.name="The sun dips into the horizon.";n=5;sunoffset=-2;Shade=1}
		if(9){DM.name="The sun is being swallowed by night.";n=4;sunoffset=18;Shade=0}
		if(10){DM.name="The night is born.";n=3;sunoffset=18;Shade=-1}
		if(11){DM.name="The night is young.";n=2;sunoffset=18;Shade=-2}
		if(12){DM.name="The night matures.";n=1;sunoffset=18;Shade=-3}
		if(13){DM.name="The night is in its prime.";n=1;sunoffset=18;Shade=-3}
		if(14){DM.name="The night ages.";n=1;sunoffset=18;Shade=-3}
		if(15){DM.name="The night is old.";n=2;sunoffset=18;Shade=-2}
		if(16){DM.name="The night is fading.";n=3;sunoffset=18;Shade=-1}
	if(n>0){if((Weather in list("clear","light fog","cloudy"))||n<8){spawn(){LightWorld(n)}}}
	//SkyUpdate(sunoffset)
proc/SunMoon(mob/p)
	/*if(p.client)
		if((p.client.settings["reflections"] in list(1,3))&&p.z in exteriors)
			var/obj/o=/HUD/background/sun
			if(TimeWeatherControl:time>=10){o=/HUD/background/moon}
			for(var/HUD/background/b in p.client.screen){del b}
			var/ex=p:client:view+1+sunoffset;var/yi=p:client:view-3;var/picx=0;var/picy=0
			while(picx<=3&&ex<=p:client:view*2+1) // while(picx<=3&&ex<=p:client:view*2+1)
				if(ex>0)
					while(picy<=7&&yi<=p:client:view*2+1)
						new o(p.client,"[ex],[yi]","[picx],[picy]")
						picy++
						yi++
				yi=p:client:view-3;picy=0;ex++;picx++
		else{for(var/HUD/background/b in p.client.screen){del b}}*/
proc/Sky(mob/p)
	/*if(p.client)
		for(var/HUD/background/sky/b in p.client.screen){del b}
		if((p.client.settings["reflections"] in list(1,3))&&p.z in exteriors)
			new /HUD/background/sky/controller(p.client)
			if(Shade<0){new /HUD/background/sky/starcontroller(p.client)}
		if((p.client.settings["reflections"] in list(0,1))&&p.z in exteriors)
			new /HUD/background/(p.client,)*/
proc/SkyUpdate(sun)
	// if(sun){for(var/PC/p in world){SunMoon(p)}}
	// for(var/PC/p in world){Sky(p)}
	/*var/area/a=locate(/area/exterior)
	a.icon=iconlist["sky[Shade]"]
	if(Weather in list("clear","light fog","cloudy"))
		a.icon_state="sky"
	else
		a.icon_state="cloud"*/




