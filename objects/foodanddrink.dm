obj/G/foodstuff
	New(L)
		LightInitialize("[initial(icon)]")
		UpdateContainers(src,L)
	gettable=1
	//var/poison
	//var/potency=0
	proc/Use(mob/M)
		..()
		UpdateContainers(src,loc)


	food
		icon='foods.dmi'
		var/amnt=0
		var/maxamnt=5
		create
			New(L,t)
				var/obj/d
				switch(t)
					if("turkey dinner")
						d=new /obj/G/foodstuff/food/turkey_dinner(L)
					if("cheese")
						d=new /obj/G/foodstuff/food/cheese(L)
					if("apple")
						d=new /obj/G/foodstuff/food/apple(L)
					if("fowl")
						d=new /obj/G/foodstuff/food/fowl(L)
					if("mutton")
						d=new /obj/G/foodstuff/food/mutton(L)
					if("grapes")
						d=new /obj/G/foodstuff/food/grapes(L)
					if("fish dinner")
						d=new /obj/G/foodstuff/food/fish_dinner(L)
				return d
		cheese
			maxamnt=3
		apple
		mutton
		fowl
		grapes
			maxamnt=10
		turkey_dinner
			maxamnt=10
		fish_dinner
			maxamnt=10
		Click()
			Use(usr)
		New()
			amnt=maxamnt
			icon_state="[name]"
			suffix="[amnt]/[maxamnt]"
			..()
		Use(mob/M)
			if(amnt>1)
				M<<"You eat [src]."
				amnt-=1
			else if(amnt==1)
				M<<"You eat the rest of [src]."
				realview(2,M)-M<<"[M] eats the rest of \his [name]."
				amnt-=1
			suffix="[amnt]/[maxamnt]"
			if(!amnt) del src
			..()
