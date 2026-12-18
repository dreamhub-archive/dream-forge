obj/furniture/crafting
	stopdirs=1
	alchemy_table
		icon='furniture.dmi'
		icon_state="alchemy table"
		Leaving(mob/OO,dd=0)
			if(!dd) dd=OO.dir
			if((stopdirs&dd)==dd)
				OO.UpdateCrafting("alchemy")
				return 0
			else
				if(ismob(OO))
					OO.UpdateCrafting("none")
					OO.UpdatePotions(0)
				return 1


