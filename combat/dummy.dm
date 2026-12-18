var/list/sparrers[]=list()

mob/dummy
	icon='dummy.dmi'
	bloodtype=null
	xpcap=200 // Should be proficient
	stuck = 1
	combat
		name="practice dummy"
		icon_state="combat male"
		bloodtype=/obj/decal/blood/straw

map/building/practice_area
	icon='shade.dmi'
	icon_state="practice"
	name=""
	mouse_opacity=0
	layer=4.5
	invisibility=51
	Leaving(atom/O)
		if(ismob(O)&&!ExistsAtFloor(/map/building/practice_area, O.loc, O.GetFloor()))
			O:ClearSparEnemies()
		return 1

