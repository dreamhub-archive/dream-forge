def/ability
	Stance
		icon='stances.dmi'
		cooldown=50
		var/list/attacktypes

		New()
			..()
			tag="ability_[name]"
		Use(mob/MM,startdir,enddir,obj/CallingAbility)
			if(!MM||locked) return 0
			if(MM.stance)
				MM.stance.End(MM)
			if(MM.stance == src)
				MM.stance = null
				MM.UpdateCombat(0)
				return 0
			else
				MM.stance = src
				Cooldown(MM)
				MM.UpdateCombat(0)
				var/obj/fx/abilityflash/NN=new(MM.loc)
				NN.Flick(icon,icon_state,MM.layer+1,MM.invisibility)
			return 5

		proc/getRandAttack(mob/M)
			if(attacktypes.len)
				return locate("ability_[ability2path[pickweight(attacktypes)]]")
			else
				return null
		Consider(mob/MM)
			return 0

		Heroic_Stand
			icon_state="heroic stand"
			desc="(Stance) Heroic Stand is a stabilizing stance that provides you and nearby \
				allies with a composure boost."
			Main(mob/MM)
				var/nn=MM.GetStatusEffect("Firm")
				if(nn<1)
					MM.incBalance(-5)
				nn=MM.GetStatusEffect("Calm")
				MM.AddStatusEffect("Heroic",50)
				if(nn<1)
					MM.incComposure(5)
				for(var/mob/NN in (((MM.party)?(MM.party.members|MM.allies):(MM.allies))&orange(MM,5)))
					NN.AddStatusEffect("Heroic",50)
					nn=NN.GetStatusEffect("Calm")
					if(nn<1)
						NN.incComposure(5)
		Dig_In
			icon_state="dig in"
			desc="(Stance) Dig In is a highly stabilizing stance."
			Main(mob/MM)
				var/nn=MM.GetStatusEffect("Planted")
				if(nn<1)
					MM.incBalance(-10)
		Stay_Lithe
			icon_state="stay lithe"
			desc="(Stance) Stay Lithe keeps your character mobile and ready for action."
			Main(mob/MM)
				var/nn=MM.GetStatusEffect("Mobile")
				if(nn>1)
					MM.incBalance(10)
		Heavy_Blows
			icon_state="heavy blows"
			desc="(Stance) Heavy Blows increases chop and sweep prevalence, sacrificing a little \
				speed for greater power."
			attacktypes=list("Swing"=10,"Sweep"=40,"Chop"=45,"Thrust"=5)
			Use(mob/MM)
				if(..())
					MM.attackspeed+=1
					MM.damage+=2
				return 5
			End(mob/MM)
				MM.attackspeed-=1
				MM.damage-=2
		Rapid_Strokes
			icon_state="rapid strokes"
			desc="(Stance) Rapid Strokes increases thrust and swipe prevalence, sacrificing a little \
				power for greater speed."
			attacktypes=list("Swing"=10,"Swipe"=45,"Thrust"=45)
			Use(mob/MM)
				if(..())
					MM.attackspeed-=1
					MM.damage-=2
				return 5
			End(mob/MM)
				MM.attackspeed+=1
				MM.damage+=2
		Sea_Legs
			icon_state="sea legs"
			desc="(Stance) Sea Legs makes you resistant to balance-altering effects."
			Use(mob/MM)
				if(..())
					MM.tmpmisc["balanceres"] += 0.5
				return 5
			End(mob/MM)
				MM.tmpmisc["balanceres"] -= 0.5

		Foundation


