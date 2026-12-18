//#define DEBUG
#define MAXSTACK 999999
var/list/kits=list("Soldier","Sentinel","Barbarian","Brawler","Wizard","Thief","Assassin","Duelist")
var/list/offsetx[]=list()
var/list/offsety[]=list()
var/list/linkedmaps[]=list()
var/list/iconlist[]=list()
var/list/texturelist[]=list()
var/iconnumber=0
var/initializing=4
var/list/exteriors[]=list()
var/list/swim[]=list()
var/list/reflections[]=list()
var/day=1
var/list/forecast[]=list()
var/list/racialbuild[]=list("Human"=92,"Sharnean"=4,"Tsïr"=2,"Maraq"=1.5,"Aka"=0.5)
var/mob/host
var/list/crimes[]=list()
var/list/stores[]=list()
var/list/invissettings[]=list()
var/list/reflects[]=list()
var/list/dirbits[]=list(1, 16, 0, 4, 2, 8, 0, 64, 128, 32)
var/skillcount=0
var/view=8
var/def/CrimeManager/CrimeManager
var/disableripples=0

world
	turf=/turf
	mob=/mob/login
	view=8
	hub="LostRealm.DreamForge"
	hub_password="NoPeeky"
	map_format = TOPDOWN_MAP//TILED_ICON_MAP //
	version=31
	tick_lag=0.5
	cache_lifespan=0
	New()
		..()
		world.log << "Starting up event controllers."
		GameController=new()
		CrimeManager=new()
		mysql = new()
		ClearAllInUse()
		world.log << "Creating skill dependencies."
		new /obj/skill()
		for(var/v in typesof(/def))
			new v()
		for(var/v in typesof(/def/ability/Basic))
			new v()
		new /def/ability/Attack()
		for(var/v in typesof(/def/status))
			new v()
		for(var/v in typesof(/def/pane))
			new v()
		for(var/v in typesof(/obj/G/raw/ingredient))
			new v()
		new /def/abstract/tablespace/Personal_Tablespace()
		new /def/abstract/tablespace/Shared_Tablespace()

		BuildMaterials()

		world.log << "Preparing water effects."
		for(var/area/underwater/u)
			u.Generate()
		sleep(10)

		initializing=3
		world.log << "Generating maps."
		for(var/vv = 1 to maxz)
			var/map/generator/gg=locate(/map/generator) in locate(1,1,vv)
			if(gg)
				gg.Generate()

		sleep(50)
		initializing=2
		maxz = unusedZ-1
		world.log << "Generated [maxz] levels at [maxx]x[maxy]."
		for(var/client/cc)
			if(cc.eye != cc.mob)
				cc.eye = Locate(9,9,"menu")
		// Inefficient =(
		world.log << "Autojoining turfs."
		for(var/turf/map/m in world)
			m.Initialize()//inf loop?
		for(var/map/m in world)
			if(!istype(m,/map/building/wall/sidewall))
				m.Initialize()
		sleep(10)
		world.log << "Autojoining wall tops."
		for(var/map/building/wall/sidewall/m)
			m.SetAutoJoin()
		sleep(10)
		for(var/map/building/wall/sidewall/m)
			m.Initialize()
		world.log << "Cleaning up."
		for(var/turf/tt)
			tt.autojoin = initial(tt.autojoin)
		for(var/map/mm)
			mm.autojoin = initial(mm.autojoin)
		initializing=1
		world.log << "Starting up weather."
		TimeWeatherControl=new()
		BackgroundControl=new()
		world.log << "Should be about done now (might be a couple things finishing up)."
		initializing=0


