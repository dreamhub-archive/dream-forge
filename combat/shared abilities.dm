def/ability/General
	Yield
		icon_state="yield"
		desc="(General Ability)  Yielding will give your opponents the option to cease combat, \
			granting you 10 seconds of sanctuary while they make a decision; during this time, \
			you cannot take damage, but you also cannot perform combat actions or move.  \
			Enemies who do not accept your yield will resume combat with you after this timer \
			expires.  You can only yield once per minute."
		cooldown=600
		Main(mob/MM)
			new /HUD/accept_yield(MM)
			done = 1
			return time+MM.GetAttackSpeed()
	Rest
		icon_state="yield"
		desc="(General Ability)  Resting will give you a minute to catch your breath and replenish your stamina."
		cooldown=1800
		Main(mob/MM)
			new /HUD/accept_yield(MM)
			done = 1
			return time+MM.GetAttackSpeed()

HUD/accept_yield
	var/mob/Targ
	var/image/yieldprompt
	//icon='trade.dmi'
	//icon_state="background"
	New(mob/targ)
		..()
		Targ=targ
		Targ.stuck=1
		Targ.tmpmisc["yielding"]=1
		loc=Targ.loc
		//layer=Targ.layer+1.5
		yieldprompt=new('trade.dmi',src,"yield",100,2)
		yieldprompt.pixel_y=24
		Targ<<"You yield to your enemies."
		for(var/mob/MM in Targ.enemies)
			if(istype(MM,/NPC))
				MM.AcceptYield(Targ)
			else
				MM<<yieldprompt
				MM<<"[Targ] wishes to yield to you (click the on-map prompt to accept)."
		//Targ<<yieldprompt
		//targ<<src
		spawn(100)
			if(Targ)
				Targ.stuck=0
				Targ.tmpmisc["yielding"]=0
			del yieldprompt
			del src
	Click()
		if(usr!=Targ)
			usr<<"You accept [Targ]'s yield."
			usr.client.images-=yieldprompt
			usr.Disengage(Targ)


mob/proc/Disengage(mob/MM)
	RemEnemy(MM)
