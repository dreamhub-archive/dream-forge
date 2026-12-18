#define DECALLIMIT 50
var/global/list/BNG[]=list()
mob/var/tmp/bloodtype=/obj/decal/blood
obj/decal
	blood
		icon='blood.dmi'
		layer=2.5
		New(icon/II,atom/LL,IS,lay,DD)
			dir=DD
			if(BNG.len>=DECALLIMIT)
				var/obj/decal/Decal=BNG[1]
				BNG.Remove(Decal)
				del Decal
			BNG.Add(src)
			icon_state="spatter[rand(1,2)]"
			pixel_x=rand(-6,6)
			pixel_y=rand(-6,6)
			loc=LL
			if(!(LL.z in exteriors))
				invisibility=lay
			layer+=6*(lay-1)
		straw
			icon='bloodstraw.dmi'
			layer=2.1

