#define QUEUEMAX 8

var/list/ability2path[]=list()
mob/proc/GetAttackSpeed()
	return attackspeed+((technique)?(technique.speed):0)
def/ability
	parent_type=/obj
	icon='abilities.dmi'
	layer=99.6
	var/tmp
		category
		angle=0
		actualangle=0
		startrange=1 // centered
		endrange=1 // centered
		time=20
		movetype
		paramtype
		attacktype = "melee"
		dmgtype
		duration=-1
		done=1
		cooldown=0
		lastused=0
		active=0
		locked=0
		stamina=5
		list/combatreqs[]=list() // List of combat skill (in use) requirements to use this ability
		list/statusreqs[]=list() // List of status effects required to use this ability (0=exact,1=greater,-1=less)
		imagepopup=0
		def/ability/callingability

	MouseDrop(over,Loc,nLoc,srccontrol,overcontrol,params)
		if(over&&istype(over,/HUD/quickslot))
			over:addItem(src)
			return

	DblClick()
		..()
		if(usr&&istype(usr,/PC)&&usr.client.cursormode=="Combat")
			Enqueue(usr,usr.dir,usr.dir)
	proc
		Use(mob/MM,startdir,enddir,obj/CallingAbility,auto=0)
			if(!MM) return 0
			callingability = CallingAbility
			if(done)
				if(locked||world.time<lastused+cooldown)
					done=1
					return 0
				Cooldown(MM)
				done=0
				if(duration>-1)
					if(!MM.tmpmisc["abilitiesinuse"])
						MM.tmpmisc["abilitiesinuse"]=new /list()
					MM.tmpmisc["abilitiesinuse"]+=src
				if(imagepopup)
					var/obj/fx/abilityflash/NN=new(MM.loc)
					NN.Flick(icon,icon_state,MM.layer+1,MM.invisibility)

			MM:incStamina(-(stamina+MM:tmpmisc["AW"]))
			var/ret=Main(MM,startdir,enddir,auto)
			if(done)
				End(MM)
			return ret
		Main(mob/MM,startdir,enddir,auto)
			done=1
			return time+MM.GetAttackSpeed()
		End(mob/MM)
			if(duration>-1&&MM&&MM.tmpmisc["abilitiesinuse"])
				MM.tmpmisc["abilitiesinuse"]-=src
			active=0
			done=1
		Cooldown(mob/MM,amnt=-1)
			if(amnt<0) amnt=cooldown
			lastused=world.time
			if(amnt)
				overlays+=icon('combatfx.dmi',"cooldown2")
				underlays+=icon('combatfx.dmi',"cooldown")
				if(MM&&MM.client) MM.UpdateQuickslots(src)
				spawn(amnt)
					overlays-=icon('combatfx.dmi',"cooldown2")
					underlays-=icon('combatfx.dmi',"cooldown")
					if(MM&&MM.client) MM.UpdateQuickslots(src)

		Maintenance(mob/User,action=0)
		Consider(mob/User)
			return 0

		Enqueue(mob/MM,dir1,dir2,ii, priority)
			if(MM.combatqueue.len<QUEUEMAX&&!locked&&!active&&world.time>=lastused+cooldown)
				MM.Enqueue(list(src,dir1,dir2),ii, priority)
				return 1

		ReqsMet(mob/MM,pass=1)
			// Actually check reqs here; are players using the right equipment, right status effects, etc.
			if(!MM)
				return 0
			if(pass)
				if(!(src in (MM.abilities["particular_[MM.technique.name]"]+MM.abilities["refined_[MM.technique.parent]"]+MM.abilities["generalized"])))
					pass=0
			if(pass)
				var/minipass = 0
				for(var/vv in combatreqs)
					minipass = 1
					for(var/xx in combatreqs[vv])
						if(!(xx in MM.tmpmisc["combatskillsinuse"]))
							minipass=0
					if(minipass)
						break
				if(!minipass&&combatreqs.len)
					pass=0
				for(var/vv in statusreqs)
					if(abs(statusreqs[vv]-(MM.GetStatusEffect(vv)-1))>abs(statusreqs[vv]))
						// This if statement is not quite accurate for the negative range; but it is probably good enough
						// It effectively gives the negative range an extra space
						pass=0
			if(pass)
				// if still pass, then actually pass
				if(locked&&MM.client)
					locked=0
					underlays-=icon('combatfx.dmi',"locked")
					overlays-=icon('combatfx.dmi',"locked2")
					MM.UpdateQuickslots(src)
				return 1
			else
				if(!locked&&MM.client)
					locked=1
					underlays+=icon('combatfx.dmi',"locked")
					overlays+=icon('combatfx.dmi',"locked2")
					MM.UpdateQuickslots(src)
				return 0

		OnMove(mob/MM)
		OnHit(mob/Owner,mob/Hitby)
			if(callingability)
				callingability.OnHit(Owner,Hitby)

		HitLoc(mob/User,turf/HitLoc,auto=0)
			if(!User||!HitLoc) return 0
			if(User.GetStatusEffect("Knocked Out")) return 0
			for(var/mob/MM in HitLoc)
				if(MM.GetFloor()==User.GetFloor()) // Add check for alliance here as well
					if(User.IsAlly(MM)||User.IsParty(MM))
						continue
					if(!User.IsEnemy(MM)&&auto)
						continue
					if(MM.GetStatusEffect("Knocked Out"))
						continue
					HitAttempt(User,MM)

		HitAttempt(mob/User,mob/Hit)
			// Check for defensive measures
			// If in a defensive mode, run the attack through that, perhaps?
			// Only use the default defensive actions here, if they can be done?
			if(!(Hit in User.enemies))
				var/override = (ExistsAtFloor(/map/building/practice_area, Hit.loc, Hit.GetFloor()) && ExistsAtFloor(/map/building/practice_area, User.loc, User.GetFloor()))
				if(override)
					if(!(usr in sparrers)) sparrers.Add(usr)
					if(!(src in sparrers)) sparrers.Add(src)
				User.Assault(Hit, override)
				User.AddEnemy(Hit, override)

			var/list/LL=list("parry"=0,"block"=0,"dodge"=0)
			//if(Hit.technique)
				//world<<"[Hit];[Hit.technique.parry];[Hit.technique.block];[Hit.technique.dodge]"
			//	LL=list("parry"=Hit.technique.parry,"block"=Hit.technique.block,"dodge"=Hit.technique.dodge)
			// Store this in tempmisc (recalculate when?  Technique change? shield change?
			// Perhaps shield modifier should be stored separately and multiplied in here?  Faster not to do that.



			if(attacktype!="magic"&&("Block" in Hit.tmpmisc["combatskillsinuse"])&&Hit.tmpmisc["Block"]+Hit.getSkillLevel("Block",1)>0)
				LL["block"]=Hit.tmpmisc["Block"]+Hit.tmpmisc["Pro_Block"]+Hit.getSkillLevel("Block",1)*2
			if(attacktype!="magic"&&attacktype!="ranged"&&("Parry" in Hit.tmpmisc["combatskillsinuse"])&&Hit.tmpmisc["Parry"]+Hit.getSkillLevel("Parry",1)>0)
				LL["parry"]=Hit.tmpmisc["Parry"]+Hit.tmpmisc["Pro_Parry"]+Hit.getSkillLevel("Parry",1)*2
			if(("Dodge" in Hit.tmpmisc["combatskillsinuse"])&&Hit.tmpmisc["Dodge"]+Hit.getSkillLevel("Dodge",1)>0&&!Hit.misc["stairs"])
				LL["dodge"]=Hit.tmpmisc["Dodge"]+Hit.tmpmisc["Pro_Dodge"]+Hit.getSkillLevel("Dodge",1)*2
			var/defense = pick(prob(LL["parry"]);"parry",prob(LL["block"]);"block",prob(LL["dodge"]);"dodge","none") // Ensure that this results in what is expected
			//world << "Dodge: [LL["dodge"]];Block: [LL["block"]];Parry: [LL["parry"]];[("Dodge" in Hit.tmpmisc["combatskillsinuse"])]"
			if(defense!="none")
				if(defense=="parry")
					// Parry effects
					// Delay next attack with that weapon? (last action+=2ish)?
					var/obj/fx/note/NN=new(Hit.loc)
					NN.Flick("parry",Hit.layer+1,Hit.invisibility)
					if(!("DualWeap" in Hit.tmpmisc["combatskillsinuse"]))
						Hit.combatlast+=2
				else if(defense=="block")
					// Block effects
					// No penalty?  Shield slows you down?
					var/obj/fx/note/NN=new(Hit.loc)
					NN.Flick("block",Hit.layer+1,Hit.invisibility)
				else
					// Dodge effects
					// Move out of swing path (backward as a last resort)
					var/vv=pick(list(1,2,4,8)-get_dir(Hit,User))
					var/turf/tt=Hit.loc
					Hit.Move(get_step(Hit,vv),Hit.dir)
					if(Hit.loc!=tt)
						var/obj/fx/note/NN=new(Hit.loc)
						NN.Flick("dodge",Hit.layer+1,Hit.invisibility)
					else
						defense="none"
			if(defense=="none")
				Hit(User,Hit)


		Hit(mob/User,mob/Hit)
			if(Hit.tmpmisc["yielding"]) return
			var/obj/fx/note/NN=new(Hit.loc)
			NN.Flick("hit",Hit.layer+1,Hit.invisibility)

			var/direction = get_dir(User,Hit) // Change this and use it properly

			var/damage = (User.damage+User.tmpmisc["Pro_[name]"]+ \
				User.tmpmisc["Pro_[direction]"]+ \
				User.tmpmisc["Pro_[movetype]"])
			// Variance
			damage = rand(max(damage-User.damagevar,1),damage+User.damagevar)
			// Add hand2hand bonus if no weapon is available
			if(!User.weapons) damage+=User.tmpmisc["Pro_Unarmed"]+User.getSkillLevel("Unarmed",1)
			// Divide with two weapons
			if(!dmgtype&&User.damagetypes.len)
				for(var/vv in User.damagetypes)
					damage+=(User.tmpmisc["Pro_[vv]"]-Hit.tmpmisc["Res_[vv]"])
			else if(dmgtype)
				damage+=(User.tmpmisc["Pro_[dmgtype]"]-Hit.tmpmisc["Res_[dmgtype]"])

			if(User.weapons>1) damage=damage/User.weapons
			// Multiply by proficiency

			damage=damage*User.technique.getProf(User)

			if(Hit.technique&&prob(Hit.tmpmisc["AP"]))
				damage-=((Hit.tmpmisc["AC"]*Hit.technique.getProf(User)*(1-0.1*Hit.GetStatusEffect("Firm")))+Hit.tmpmisc["Res_[movetype]"]+Hit.tmpmisc["Res_[direction]"])
			damage=round(damage)
			if(damage>0)
				Hit.TakeDamage(damage, User)
				if(User.technique)
					// Need to distinguish between melee and ranged?
					User.incSkill(User.technique.name, damage/20,Hit.xpcap)
					if(Hit.technique&&Hit.technique.learnable)
						User.incSkill(Hit.technique.name, damage/30,Hit.xpcap)
				if(Hit.bloodtype&&!User.tmpmisc["swimming"])
					spawn(){new Hit.bloodtype(,get_step(Hit,get_dir(Hit,User)),,Hit.GetFloor(),get_dir(Hit,User))}
			if(callingability)
				callingability.Hit(User,Hit)

	Attack
		icon='base moves.dmi'
		icon_state="attack"
		New()
			..()
			tag="ability_attack"

	Basic
		icon='base moves.dmi'
		New()
			..()
			tag="ability_[startrange];[endrange];[angle]"
			ability2path[name]="[startrange];[endrange];[angle]"

		Swipe
			angle=2
			actualangle=45
			startrange=2
			endrange=2
			time=10
			icon_state="swipe"
			stamina=2
			Main(mob/MM,startdir,enddir,auto=0)
				MM.setDir(enddir)
				MM.CardinalDir()
				MM.Swoosh("swipe",startdir,(dirbits[startdir]/dirbits[enddir]) in list(2,0.0078125),3,src,auto)
				done=1
				return(..())

		Swing
			angle=4
			actualangle=90
			startrange=2
			endrange=2
			icon_state="swing"
			stamina=4
			Main(mob/M,startdir,enddir,auto=0)
				M.setDir(enddir)
				M.CardinalDir()
				M.Swoosh("swing",startdir,(dirbits[startdir]/dirbits[enddir]) in list(4,0.015625),4,src,auto)
				return(..())
		Sweep
			angle=8
			actualangle=135
			startrange=2
			endrange=2
			icon_state="sweep"
			time=30
			stamina=6
			Main(mob/M,startdir,enddir,auto=0)
				M.setDir(enddir)
				M.CardinalDir()
				M.Swoosh("sweep",startdir,(dirbits[startdir]/dirbits[enddir]) in list(8,0.03125),5,src,auto)
				return(..())
		Thrust
			angle=0
			startrange=1
			endrange=2
			icon_state="thrust"
			time=10
			stamina=2
			Main(mob/M,startdir,enddir,auto=0)
				M.setDir(enddir)
				M.CardinalDir()
				M.Swoosh("thrust",startdir,0,2,src,auto)
				return(..())
		Chop
			angle=16
			startrange=2
			endrange=2
			icon_state="chop"
			stamina=4
			Main(mob/M,startdir,enddir,auto=0)
				M.setDir(enddir)
				M.CardinalDir()
				M.Swoosh("chop",startdir,0,3,src,auto)
				return(..())
