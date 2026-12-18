var/Weather="clear"
var/Shade=0
var/Lightning=0
var/weatherext
var/weatherint
proc/Changeweather(t)
	//var/area/a=locate(/area/exterior)
	//var/bg="sky"
	//a:underlays-=locate(bg)
	//a:underlays-=/obj/weather/background/cloudy
	//a:underlays-=a:underlays
	//a:overlays-=a:overlays
	switch(t)
		//if("clear")
			//bg="sky"
		if("overcast")
			WeatherSound("clear")
			for(var/area/watersurface/WS)
				WS.overlays-=icon(iconlist["water.dmi[WS.color]nonenone"],"rain")
			if(Lighting>7){LightWorld(7)}
			//bg="cloud"
		if("light fog")
			//bg="sky"
		if("medium fog")
		if("heavy fog")
			//bg="sky"
		if("sprinkle")
			WeatherSound("rain")
			for(var/area/watersurface/WS)
				WS.overlays-=icon(iconlist["water.dmi[WS.color]nonenone"],"rain")
				WS.overlays+=icon(iconlist["water.dmi[WS.color]nonenone"],"rain")
			//bg="cloud"
		if("drizzle")
			//bg="cloud"
		if("shower")
			//bg="cloud"
		if("rain")
			//bg="cloud"
			if(Lighting>5){LightWorld(5)}
		if("downpour")
			//bg="cloud"
			if(Lighting>4){LightWorld(4)}
		if("flakes")
			//bg="cloud"
		if("flurry")
			//bg="cloud"
		if("snow")
			//bg="cloud"
		if("blizzard")
			//bg="cloud"
			if(Lighting>6){LightWorld(6)}
		if("white out")
			//bg="cloud"
			if(Lighting>5){LightWorld(5)}
		if("light dust storm")
			//bg="cloud"
			if(Lighting>6){LightWorld(6)}
		if("medium dust storm")
			if(Lighting>5){LightWorld(5)}
		if("heavy dust storm")
			//bg="cloud"
			if(Lighting>4){LightWorld(4)}
	if(t){Weather=t}
	SkyUpdate()
	for(var/PC/P in world)
		P.UpdateWeather()

mob/proc/UpdateWeather()
	if(!client) return
	for(var/obj/weather/W in client.screen)
		client.screen-=W
	if(BackgroundControl)
		BackgroundControl.Sky(src)
	if(client.titlescreen||!(z in exteriors)) return
	switch(Weather)
		//if("clear")
			//bg="sky"
		if("overcast")
			WeatherSound("clear")
		if("light fog")
			client.screen+=new /obj/weather/light_fog()
		if("medium fog")
			client.screen+=new /obj/weather/medium_fog()
		if("heavy fog")
			client.screen+=new /obj/weather/heavy_fog()
		if("sprinkle")
			client.screen+=new /obj/weather/sprinkle()
		if("drizzle")
			client.screen+=new /obj/weather/drizzle()
		if("shower")
			client.screen+=new /obj/weather/shower()
		if("rain")
			client.screen+=new /obj/weather/rain()
		if("downpour")
			client.screen+=new /obj/weather/downpour()
		if("flakes")
			client.screen+=new /obj/weather/flakes()
		if("flurry")
			client.screen+=new /obj/weather/flurry()
		if("snow")
			client.screen+=new /obj/weather/snow()
		if("blizzard")
			client.screen+=new /obj/weather/blizzard()
		if("white out")
			client.screen+=new /obj/weather/white_out()
		if("light dust storm")
			client.screen+=new /obj/weather/light_dust_storm()
		if("medium dust storm")
			client.screen+=new /obj/weather/medium_dust_storm()
		if("heavy dust storm")
			client.screen+=new /obj/weather/heavy_dust_storm()
proc/WeatherSound(T)
	switch(T)
		if("rain")
			weatherint='rainint.wav'
			weatherext='rain.wav'
		else
			weatherext=null
			weatherint=null
	for(var/PC/p in world)
		p:Soundset()
/*proc/Lightning()
	if(Lightning) return
	Lightning+=1
	spawn while(Lightning==1&&Weather in list("sprinkle","drizzle","shower","rain","downpour"))
		sleep(-1)
		if(Weather=="sprinkle")
			if(prob(5))
				LightningStrike()
			sleep(rand(100,600))
		if(Weather=="drizzle")
			if(prob(5))
				LightningStrike()
			sleep(rand(75,300))
		if(Weather=="shower")
			if(prob(5))
				LightningStrike()
			sleep(rand(50,200))
		else if(Weather=="rain")
			if(prob(10))
				LightningStrike()
			sleep(rand(50,150))
		else if(Weather=="downpour")
			if(prob(15))
				LightningStrike()
			sleep(rand(50,300))
	Lightning-=1
proc/LightningStrike()
	var/area/a=locate(/area/exterior)
	a.overlays+=/obj/weather/flash
	sleep(rand(1,3))
	a.overlays-=/obj/weather/flash
	if(prob(25))
		a.overlays+=/obj/weather/flash
		sleep(rand(1,3))
		a.overlays-=/obj/weather/flash
	spawn(rand(5,100))
		for(var/PC/p in world)
			p.Sound('Thunder1.wav','Thunder1int.wav',8)*/
obj/weather
	layer=99
	screen_loc="1,1 to 17,17"
	mouse_opacity=0
	//icon='weather.dmi'
	light_fog
		icon='lightfog.png'
		screen_loc="1,1"
		//icon_state="light fog"
	medium_fog
		icon='fog.png'
		screen_loc="1,1"
	heavy_fog
		icon='heavyfog.png'
		screen_loc="1,1"
	sprinkle
		icon='rain.dmi'
		icon_state="sprinkle"
	drizzle
		icon='rain.dmi'
		icon_state="drizzle"
	shower
		icon='rain.dmi'
		icon_state="shower"
	rain
		icon='rain.dmi'
		icon_state="rain"
	downpour
		icon='rain.dmi'
		icon_state="downpour"
	flakes
		icon='flakes.dmi'
		icon_state="flakes"
	flurry
		icon='flurries.dmi'
		icon_state="flurry"
	snow
		icon='snow.dmi'
		icon_state="snow"
	blizzard
		icon='blizzard.dmi'
		icon_state="blizzard"
	white_out
		icon='whiteout.dmi'
		icon_state="whiteout"
	light_dust_storm
		icon='dustlight.dmi'
		icon_state="dustlight"
	medium_dust_storm
		icon='dustmed.dmi'
		icon_state="dustmed"
	heavy_dust_storm
		icon='dustheavy.dmi'
		icon_state="dustheavy"
	flash
		icon='flash.dmi'
		icon_state="flash"
	background
		layer=0.6
		New(icon/i,l)
			icon=i
			layer=l

		clear
			layer=0.9
			icon='background.dmi'
			New(state)
				if(state)
					icon=iconlist["bgclear[Shade]"]
					icon_state="[state]"
					tag="bgclear[state]"
				else if(!locate("bgclear1"))
					for(var/v in list(-3,-2,-1,0,1,2,3,4,5))
						new /obj/weather/background/clear("[v]")
				else
					del src
		cloudy
			layer=1.1
			icon='background2.dmi'
			New(state)
				if(state)
					icon_state="[state]"
					tag="bgcloudy[state]"
				else if(!locate("bgcloudy1"))
					for(var/v in list(-3,-2,-1,0,1,2,3,4,5))
						new /obj/weather/background/cloudy("[v]")
				else
					del src

