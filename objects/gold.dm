obj/G
	var/amount
	proc/Combine(obj/O)

	proc/Update_Suffix()
		if(amount)
			if(amount>MAXSTACK)
				amount=MAXSTACK
			suffix="[amount]"
	gold
		worth=1
		stackable=1
		icon='gold.dmi'
		name="Torins"
		icon_state="gold"
		Update_Suffix()
			suffix="[amount]"
			if(amount==1)
				icon_state="one"
			else if(amount==2)
				icon_state="couple"
			else if(amount<5)
				icon_state="few"
			else if(amount<10)
				icon_state="several"
			else if(amount<15)
				icon_state="many"
			else if(amount<30)
				icon_state="lots"
			else if(amount<100)
				icon_state="ton"
			else if(amount<150)
				icon_state="hoard"
			else if(amount<200)
				icon_state="hoard2"
			else
				icon_state="hoard3"


