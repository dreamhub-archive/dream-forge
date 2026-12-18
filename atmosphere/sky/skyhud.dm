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

#define MOONS_ENABLED 1

var/global/HUD/background/BackgroundControl/BackgroundControl

HUD/background
	name=""
	icon='background.dmi'
	layer=4.1 //above water but below reg ground?
	mouse_opacity=2
	invisibility=1
	proc/IconInit()
		// Store these to iconlist
		var/icon/i=new(icon)
		i.Blend(rgb(0,0,0,100),ICON_SUBTRACT)
		icon=i
	New(client/C,sl,pic)
		if(sl)
			screen_loc=sl
		if(pic)
			icon_state=pic
		if(istype(C,/client))
			C:screen+=src
		// IconInit()
/*	base
		New(client/C,l)

			icon=iconlist["sky[Shade]"]
			if(Weather in list("clear","light fog","cloudy"))
				a.icon_state="sky"
			else
				a.icon_state="cloud"*/
	BackgroundControl
		icon=null
		var/list/HUD/background/element[]=list()
		var/list/HUD/background/allelements[]=list()
		var/lastweather="none" // Force an immediate update.
		var/lasttime="17" // Impossible time; this prompts an immediate update.
		var/sorrowloc=17
		var/tranqloc=14
		New()
			// Configure base and cloud backgrounds; skies need to be generated somewhere in here.
			var/HUD/background/overcast/O=new(Locate(1,1,"sky"))
			element["overcast"]=O
			allelements+=O
			var/HUD/background/sky/S=new(Locate(1,1,"sky"))
			element["base"]=S
			allelements+=S
			var/HUD/background/nightsky/ns=new(Locate(1,1,"sky"))
			element["stars"]=ns
			allelements+=ns
			var/HUD/background/clouds/cl=new(Locate(1,1,"sky"))
			element["clouds"]=cl
			allelements+=cl

			// Configure sun
			var/HUD/background/sun/sun=new(Locate(8,6,"sky"))
			element["sun"]=sun
			allelements+=sun

			// Configure moons
			if(MOONS_ENABLED)
				var/HUD/background/Tranquility/tran=new(Locate(4,3,"sky"))
				element["tranq"]=tran
				allelements+=tran
				element["sorrow"]=list()
				var/HUD/background/Sorrow/sor=new(Locate(8,4,"sky"))
				element["sorrow"]=sor
				allelements+=sor

			var/HUD/time_weather_markers/day_marker/DM = new(Locate(1,1,"sky"))
			DM.Update(0,-20,1)
			//allelements+=DM
			element["daymarker"]=DM
			var/HUD/time_weather_markers/night_marker/NM = new(Locate(1,1,"sky"))
			NM.Update(0,-20,0)
			//allelements+=NM
			element["nightmarker"]=NM
			GameController.AddReceiver(src)
			..()

		EventCycle(world_time)
			if("[TimeWeatherControl.time]"!=lasttime)
				lasttime="[TimeWeatherControl.time]"
				var/HUD/background/sun/s=element["sun"]
				if(s)
					s.Update(sunoffset)

				if(MOONS_ENABLED)
					tranqloc-=1
					if(tranqloc<-20)
						tranqloc=17
					var/HUD/background/Tranquility/tranq=element["tranq"]
					if(tranq)
						tranq.Update(tranqloc,TimeWeatherControl.time>=10?1:0)
					sorrowloc-=2
					if(sorrowloc<-20)
						sorrowloc=17
					var/HUD/background/Sorrow/sor = element["sorrow"]
					if(sor)
						sor.Update(sorrowloc,TimeWeatherControl.time>=10?1:0)
				// Update variable blue background
				var/HUD/background/sky/Base=element["base"]
				var/T="[TimeWeatherControl.time]"
				var/TNum=TimeWeatherControl.time
				if(T==MMORN)
					Base.icon_state="sky5"
				else if(T==EMORN||T==LAFT)
					Base.icon_state="sky4"
				else if(T==EVEN||T==DAWN)
					Base.icon_state="sky3"
				else if(T==EENITE||T==LLNITE)
					Base.icon_state="sky2"
				else if(T==MENITE||T==MLNITE)
					Base.icon_state="sky1"
				if(T==EENITE)
					var/HUD/background/nightsky/ns = element["stars"]
					if(ns)
						ns.icon='nightskyb.png'
				else if(T==LLNITE)
					var/HUD/background/nightsky/ns = element["stars"]
					if(ns)
						ns.icon='nightskya.png'
				if(TNum<text2num(EENITE))
					var/HUD/time_weather_markers/day_marker/DM=element["daymarker"]
					DM.Update(-(9-TNum)*14,-abs(text2num(NOON)-TNum)*1,0)

					var/HUD/time_weather_markers/night_marker/NM=element["nightmarker"]
					NM.Update(0,0,1)
				else
					var/HUD/time_weather_markers/day_marker/DM=element["daymarker"]
					DM.Update(0,0,1)

					var/HUD/time_weather_markers/night_marker/NM=element["nightmarker"]
					NM.Update(-(16-TNum)*18,-abs(text2num(MIDN)-TNum)*1,0)


			if(Weather!=lastweather)
				if(Weather=="cloudy")
					var/HUD/cl=element["clouds"]
					if(cl)
						cl.invisibility=0
				else if(lastweather=="cloudy")
					var/HUD/cl=element["clouds"]
					if(cl)
						cl.invisibility=100
				if(Weather!="clear"&&Weather!="cloudy")
					var/HUD/background/overcast/O=element["overcast"]
					if(O)
						O.invisibility=0
				else
					var/HUD/background/overcast/O=element["overcast"]
					if(O)
						O.invisibility=100
				lastweather=Weather


		proc
			AddHUD(mob/pp)
				if(pp.client)
					pp.client.screen+=element["daymarker"]
					pp.client.screen+=element["nightmarker"]
			Sky(mob/p)
				if(p.client)
					if(p.z in exteriors)
						for(var/v in allelements)
							if(!(v in p.client.screen))
								p.client.screen+=v
					else
						for(var/v in allelements)
							p.client.screen-=v

	sun
		layer=4.7
		icon='_sun.png'
		New()
			screen_loc="[x],[y]"
		proc/Update(newx)
			invisibility=0
			if(newx>15||newx<1)
				invisibility=100
			else
				x=newx
				screen_loc="[x],[y]"



	Tranquility
		icon='tranq.png'
		layer=4.75
		New()
			screen_loc="[x],[y]"
		proc/Update(newx,night=0)
			invisibility=0
			if(night)
				icon='tranq.PNG'
			else
				icon='tranqd.PNG'
			if(newx>15||newx<1)
				invisibility=100
			else
				x=newx
				screen_loc="[x],[y]"
	Sorrow
		icon='sorrow.png'
		layer=4.8
		New()
			screen_loc="[x],[y]"
		proc/Update(newx,night=0)
			invisibility=0
			if(night)
				icon='sorrow.png'
			else
				icon='sorrowd.png'
			if(newx>14||newx<1)
				invisibility=100
			else
				x=newx
				screen_loc="[x],[y]"
	clouds
		layer=4.9
		icon='clouds.png'
		icon_state=""
		screen_loc="1,1"
		mouse_opacity = 0

	sky
		layer=4.4 // Just above wall archs underwater
		icon='sky.dmi'
		icon_state="sky1"
		screen_loc="1,1 to 17,17"
	overcast
		layer=4.85 // Just above wall archs underwater
		icon='sky.dmi'
		icon_state="cloud"
		screen_loc="1,1 to 17,17"
	nightsky
		layer=4.59 // Just above wall archs underwater, but below the blue sky
		icon='nightskya.png'
		icon_state=""
		screen_loc="1,1"

HUD
	time_weather_markers
		icon='timeweatherdisp.dmi'
		layer=101
		proc/Update(ex,yi,invis)
			screen_loc="17:[ex],17:[yi]"
			if(invis)
				invisibility = 101
			else
				invisibility = 0
		day_marker
			icon_state="sun"
		night_marker
			icon_state="tranq"