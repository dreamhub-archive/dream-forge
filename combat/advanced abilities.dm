#define QUEUEMAX 8

// Add dodge cap
// treat stuck as bitflag!
// what happens if a player is knocked out in the middle of one of these stuck moves?
//  Maybe force one of them to knock you out in the middle to test it?
//  Create damage objects, so we can pass damage overrides to strokes

def/ability
	Click()
		usr.HelpDisplay(name,desc)
	Strike
		var/tmp
			varone=0
			vartwo=0
			varthree=0
			varfour=0
			mob/varmob
		stamina=10
		imagepopup=1
		// Most strikes require that you aren't too tired
		statusreqs=list("Tired"=2)
		New()
			..()
			tag="ability_[name]"
		Shield_Bash
			icon_state="shield bash"
			cooldown=50
			time=2
			combatreqs=list("Need a Shield"=list("Block"))
			desc="Perform a free blunt damage swing with your shield."
			Main(mob/MM,var1,var2)
				var/hit=0
				for(var/mob/Enemy in (MM.enemies&realview(1,MM)))
					hit=get_dir(MM,Enemy)
					break
				if(!hit)
					hit=MM.dir
				if(hit)
					var/def/ability/Basic/Swing/SW=locate("ability_2;2;4")
					MM.tmpmisc["Pro_Swing"]+=5
					SW.Use(MM,getStartFromAngle(hit,90,pick(0,1)),hit)
					spawn(5) MM.tmpmisc["Pro_Swing"]-=5
				done=1
				return time+MM.GetAttackSpeed()
			Consider(mob/MM)
				for(var/mob/mm in (MM.enemies&realview(1,MM)))
					return prob(50)
		Pummel
			icon_state="pummel"
			cooldown=50
			time=3
			combatreqs=list("Need a Blunt Weapon"=list("Blunt"), "Or fists"=list("Unarmed"))
			desc="Perform a rapid series of blunt or unarmed swipes followed by a crushing overhead blow."
			Main(mob/MM,var1,var2)
				if(!varthree)
					varthree=4
				MM.stuck=1
				if(varthree>0)
					var/enddir=MM.dir
					for(var/mob/Enemy in (MM.enemies&realview(1,MM)))
						enddir=get_dir(MM,Enemy)
						// If Enemy is in front of the user, then they are the preferred target
						if(enddir==MM.dir)
							break
					if(enddir)
						var/def/ability/Basic/Swipe/SW=locate("ability_2;2;2")
						MM.tmpmisc["Pro_Swipe"]+=5
						SW.Use(MM,getStartFromAngle(enddir,45,varthree%2,enddir))
						spawn(5) MM.tmpmisc["Pro_Swipe"]-=5
					varthree--
				if(!varthree)
					MM.stuck=0
					varthree=0
					done=1
					time+=10
				return time
			Consider(mob/MM)
				if(locate(/mob) in (MM.enemies&realview(1,MM)))
					return 1
				else
					return 0


		Whirlwind_Sweep
			icon_state="whirlwind sweep"
			cooldown=100
			time=5
			desc="Perform two opposite sweep attacks simultaneously, striking all adjacent \
				targets for additional damage.  Requires a polearm or dual-wielding \
				to perform."
			combatreqs=list("Polearm"=list("Pole"),"Dual Wielding"=list("DualWeap"))
			Main(mob/MM,var1,var2)
				var/hit=0
				for(var/mob/Enemy in (MM.enemies&realview(1,MM)))
					hit=get_dir(MM,Enemy)
					break
				if(!hit)
					hit=MM.dir
				if(hit)
					var/def/ability/Basic/Sweep/SW=locate("ability_2;2;8")
					var/DD=pick(0,1)
					SW.Use(MM,getStartFromAngle(hit,135,DD),hit,src)
					SW.Use(MM,getStartFromAngle(turn(hit,180),135,DD),turn(hit,180),src)
				done=1
				return time+MM.GetAttackSpeed()
			Consider(mob/MM)
				for(var/mob/mm in (MM.enemies&realview(1,MM)))
					return prob(50)
		Trip
			icon_state="trip"
			cooldown=100
			time=5
			desc="Perform a sweep attack; enemies hit by the sweep lose balance, \
				and off-balance enemies are knocked prone. Most effective with polearms."
			Main(mob/MM,var1,var2)
				done=0
				var/hit=0
				for(var/mob/Enemy in (MM.enemies&realview(1,MM)))
					hit=get_dir(MM,Enemy)
					break
				if(!hit)
					hit=MM.dir
				if(hit)
					var/def/ability/Basic/Sweep/SW=locate("ability_2;2;8")
					MM.tmpmisc["Pro_Sweep"]+=5
					SW.Use(MM,getStartFromAngle(hit,135,pick(0,1)),hit,src)
					spawn(5) MM.tmpmisc["Pro_Sweep"]-=5
				done=1
				return time+MM.GetAttackSpeed()
			Hit(mob/User,mob/Hit)
				if(Hit.HasStatusEffect("Off-Balance"))
					Hit.AddStatusEffect("Prone",50)
				else
					Hit.incBalance(25)
					Hit.AddStatusEffect("Stunned",20)
			Consider(mob/MM)
				for(var/mob/mm in (MM.enemies&realview(1,MM)))
					return prob(50)

		// Completely unfinished; ignore this one
		Impale
			icon_state="trip"
			cooldown=50
			time=5
			combatreqs=list("Blades"=list("Bladed"),"Polearms"=list("Pole"))
			Main(mob/MM,var1,var2)
				done=0
				var/hit=0
				for(var/mob/Enemy in (MM.enemies&realview(1,MM)))
					hit=get_dir(MM,Enemy)
					break
				if(!hit)
					hit=MM.dir
				if(hit)
					var/def/ability/Basic/Swing/SW=locate("ability_2;2;4")
					MM.tmpmisc["Pro_Sweep"]+=5
					SW.Use(MM,getStartFromAngle(hit,90,pick(0,1)),hit,src)
					spawn(5) MM.tmpmisc["Pro_Sweep"]-=5
				done=1
				return time+MM.GetAttackSpeed()
			Hit(mob/Owner,mob/Hitby)
				//world<<"Hey there: [Owner];[Hitby]"
			Consider(mob/MM)
				for(var/mob/mm in (MM.enemies&realview(1,MM)))
					return prob(50)



		Charge
			icon_state="charge"
			duration=0
			cooldown=50
			time=5
			statusreqs=list("Tired"=5)
			desc="Dash forward several spaces, swinging once an enemy is in range. \
				Swing deals additional damage per space traveled during the charge."
			Main(mob/MM,var1,var2)
				if(!varfour)
					varfour=8
					varthree=2-round(((MM.getSkillLevel("ProwPhys")-MM.tmpmisc["AW"])+1)/3)
					time=max(varthree,1)
				MM.stuck=1
				var/hit=0
				if(varfour>0)
					if(!MM.tmpmisc["swimming"])
						new /obj/fx/effect/dust(MM.loc,2,MM.layer-1,MM.invisibility)
					else
						hit=1
					var/turf/tt=MM.loc
					MM.Move(get_step(MM,var1))
					if(MM.loc==tt)
						hit=1
					MM.misc["balance"]+=5
					for(var/mob/Enemy in (MM.enemies&realview(1,MM)))
						hit=1
						var/def/ability/Basic/Swing/SW=locate("ability_2;2;4")
						var/enddir=get_dir(MM,Enemy)
						MM.tmpmisc["Pro_Swing"]+=2*(8-varfour)
						SW.Use(MM,getStartFromAngle(enddir,90,pick(0,1)),enddir)
						spawn(5) MM.tmpmisc["Pro_Swing"]-=2*(8-varfour)
						break
					varfour--
				if(hit||!varfour)
					MM.stuck=0
					varfour=0
					done=1
					time+=10
				return time
			Consider(mob/MM)
				for(var/mob/mm in ((MM.enemies&realview(7,MM))-realview(3,MM)))
					if(abs(mm.x-MM.x)<2||abs(mm.y-MM.y)<2)
						if(prob(get_dist(mm,MM)*10))
							MM.dir=MM.setDir(mm)
							return 1
				return 0

		Storm
			icon_state="charge"
			duration=0
			cooldown=50
			time=5
			statusreqs=list("Tired"=5)
			combatreqs=list("Has a shield" = "Block")
			desc="Use a shield to plow forward several spaces, pushing away nearby enemies and dealing \
				massive damage to those in your path."
			Main(mob/MM,var1,var2)
				if(!varfour)
					varfour=8
					varthree=4-round(((MM.getSkillLevel("ProwPhys")-MM.tmpmisc["AW"])+1)/3)
					time=max(varthree,2)
				MM.stuck=1
				var/hit=0
				if(varfour>0)
					if(!MM.tmpmisc["swimming"])
						new /obj/fx/effect/dust(MM.loc,2,MM.layer-1,MM.invisibility)
					else
						hit=1
					var/turf/tt=MM.loc
					MM.Move(get_step(MM,var1))
					if(MM.loc==tt)
						hit=1
					MM.misc["balance"]+=2
					//Push back orthogonally adjacent enemies
					for(var/mob/Enemy in get_step(MM,turn(MM.dir,90)))
						if(MM.IsEnemy(Enemy))
							Enemy.Move(get_step(Enemy,turn(MM.dir,90)))
							// They aren't hurt, yet

					// Hit and push any enemy in front
					for(var/mob/Enemy in get_step(MM,MM.dir))
						if(MM.IsEnemy(Enemy))
							var/def/ability/Basic/Thrust/SW=locate("ability_2;2;1")
							var/enddir = get_step(MM,Enemy)
							MM.tmpmisc["Pro_Thrust"]+=2*(8-varfour)
							SW.Use(MM,getStartFromAngle(enddir,90,pick(0,1)),enddir)
							spawn(5) MM.tmpmisc["Pro_Thrust"]-=2*(8-varfour)
							Enemy.Move(get_step(Enemy,pick(turn(MM.dir,90),turn(MM.dir,-90))))
					varfour--
				// If we've hit something that blocks progress or run out of juice (varfour)
				// then shut it down
				if(hit||!varfour)
					MM.stuck=0
					varfour=0
					done=1
					time+=10
				return time

			// The AI uses this proc to determine if this ability will benefit them at this point
			// In this case, they look to see if there are any mobs along their relative axes
			Consider(mob/MM)
				for(var/mob/mm in ((MM.enemies&realview(7,MM))-realview(3,MM)))
					if(!abs(mm.x-MM.x)||!abs(mm.y-MM.y))
						if(prob(get_dist(mm,MM)*10))
							MM.dir=MM.setDir(mm)
							return 1
				return 0



		Pounce
			icon_state="pounce"
			duration=0
			cooldown=50
			time=5
			statusreqs=list("Tired"=3)
			desc="Leap forward several spaces, dealing thrust damage and potentially knocking \
				an enemy to the ground."
			Main(mob/MM,var1,var2)
				if(!varfour)
					varfour=4
					varthree=2-round(((MM.getSkillLevel("ProwPhys")-MM.tmpmisc["AW"])+1)/3)
					time=max(varthree,1)
				MM.stuck=1
				var/hit=0
				if(varfour>0)
					if(!MM.tmpmisc["swimming"])
						new /obj/fx/effect/dust(MM.loc,2,MM.layer-1,MM.invisibility)
					else
						hit = 1
					var/turf/tt=MM.loc
					var/turf/NewT = get_step(MM,var1)
					if(!NewT)
						varfour = 0
						hit = 1
					else
						MM.Move(NewT)
						if(MM.loc==tt)
							hit = 1
						MM.misc["balance"]+=5
						for(var/mob/Enemy in (MM.enemies&NewT.contents))
							hit = 1
							var/def/ability/Basic/Swing/SW=locate("ability_1;2;0")
							var/enddir=get_dir(MM,Enemy)
							MM.tmpmisc["Pro_Thrust"]+=2*(4)
							SW.Use(MM,getStartFromAngle(enddir,90,pick(0,1)),enddir,src)
							spawn(5) MM.tmpmisc["Pro_Thrust"]-=2*(4)
							break
						varfour--
				if(hit||!varfour)
					MM.stuck=0
					varfour=0
					done=1
					time+=10
				return time
			Hit(mob/User,mob/Hit)
				if(Hit.HasStatusEffect("Off-Balance"))
					Hit.AddStatusEffect("Prone",50)
				else
					Hit.incBalance(25)
					Hit.AddStatusEffect("Stunned",50)
			Consider(mob/MM)
				for(var/mob/mm in ((MM.enemies&realview(7,MM))-realview(3,MM)))
					if(abs(mm.x-MM.x)<2||abs(mm.y-MM.y)<2)
						if(prob(get_dist(mm,MM)*10))
							MM.dir=MM.setDir(mm)
							return 1
				return 0
		Lunge
			icon_state="lunge"
			duration=0
			cooldown=50
			time=5
			combatreqs=list("Blades"=list("Bladed"),"Polearms"=list("Pole"))
			desc="Leap forward several spaces to deliver a thrusting blow before leaping \
				back.  Deals bonus damage per square traveled during the lunge."
			Main(mob/MM,var1,var2)
				if(!varfour)
					varfour=1
					vartwo = 1
					done = 0
					varthree=2-round(((MM.getSkillLevel("ProwPhys")-MM.tmpmisc["AW"])+1)/3)
					//time=max(varthree,1)
					time = 1
				MM.stuck=1
				var/hit=0
				if(vartwo == 1)
					if(MM.tmpmisc["swimming"])
						hit=1
					var/turf/tt=MM.loc
					MM.Move(get_step(MM,var1))
					if(MM.loc==tt)
						hit=1
					MM.misc["balance"]+=5
					for(var/mob/Enemy in (MM.enemies&realview(1,MM)))
						hit=1
						var/def/ability/Basic/Swing/SW=locate("ability_1;2;0")
						var/enddir=get_dir(MM,Enemy)
						MM.tmpmisc["Pro_Thrust"]+=2*(4)
						SW.Use(MM,getStartFromAngle(enddir,90,pick(0,1)),enddir,src)
						spawn(5) MM.tmpmisc["Pro_Thrust"]-=2*(4)
						break
					varfour++
					if(varfour>3)
						hit=1
					if(hit)
						vartwo=0
				else
					if(MM.tmpmisc["swimming"])
						hit=2
					var/turf/tt=MM.loc
					MM.Move(get_step(MM,turn(var1,180)))
					MM.dir=var1
					if(MM.loc==tt)
						hit=2
					MM.misc["balance"]+=5
					varfour--
					if(varfour==1)
						hit=2

				if(hit==2)
					vartwo = 0
					varfour = 0
					done = 1
					time+=10
					MM.stuck = 0
				return time
			Hit(mob/User,mob/Hit)
				//world<<"[User];[Hit]"
			Consider(mob/MM)
				for(var/mob/mm in ((MM.enemies&realview(4,MM))))
					if(abs(mm.x-MM.x)<2||abs(mm.y-MM.y)<2)
						if(prob(get_dist(mm,MM)*10))
							MM.dir=MM.setDir(mm)
							return 1
				return 0

	General
		New()
			..()
			tag="ability_[name]"

		Settle
			icon_state="settle"
			cooldown = 100
			Main(mob/MM)
				MM.incBalance(-20)
				done = 1
				return time+MM.GetAttackSpeed()
		Percolate
			icon_state="percolate"
			cooldown = 100
			statusreqs=list("Indifferent"=1)
			Main(mob/MM)
				MM.incComposure(-20)
				done = 1
				return time+MM.GetAttackSpeed()
		Cool_Off
			name="Cool Off"
			icon_state="cool off"
			cooldown = 100
			Main(mob/MM)
				MM.incComposure(20)
				done = 1
				return time+MM.GetAttackSpeed()
		Second_Wind
			name="Second Wind"
			icon_state="second wind"
			cooldown=600
			Main(mob/MM)
				MM.incStamina(300)
				done = 1
				return time+MM.GetAttackSpeed()
		/*Rest
			icon_state="rest"
			var/varfour=0
			OnHit(Owner, HitBy)
				done = 1
			Main(mob/MM)
				if(!varfour)
					varfour=50
				MM.incStamina(10)
				MM.incHealth(10)
				if(varfour==1)
					done = 1
				varfour--*/

	Audible
		New()
			..()
			tag="ability_[name]"

		Stack_Up
			name="Stack Up!"
			// The goal of this ability was to give adjacent allies a bonus
			// and you a bonus for each adjacent ally.
		Taunt
			var/varfour=0
			icon_state="taunt"
			cooldown=100 // Increase this cooldown to 100
			time=10 // Taunting does take some time
			desc="Take a moment to taunt your enemies, reducing their composure while bolstering your own.  \
				This will delay your next action by a couple of seconds."
			Main(mob/MM,var1,var2)
				if(!varfour)
					varfour=2
					done=0
					MM.stuck=1
				varfour--

				if(!varfour&&!done)
					MM.stuck=0
					done=1
					varfour=0
					for(var/mob/mm in MM.enemies)
						if(mm in realview(5,MM))
							mm.incComposure(-25)
							MM.incComposure(10)
				else if(done)
					varfour=0
					MM.stuck = 0
				return time
			Consider(mob/MM,mob/list/enemies)
				if(length(enemies))
					return prob(length(enemies)*10) // Odds of using this increase as more enemies are present
		Growl
			var/varfour=0
			icon_state="growl"
			cooldown=100
			time=0 // Growling takes no time
			desc="Increase your rage as a free action."
			Main(mob/MM,var1,var2)
				if(!varfour)
					varfour=2
				MM.incComposure(-20)
				/*for(var/mob/mm in MM.enemies)
					if(mm in realview(5,MM))
						mm.incComposure(-25)
						MM.incComposure(10)*/
				done=1
				return time
			Consider(mob/MM,mob/list/enemies)
				if(MM.getComposure()>25)
					return 1

			OnHit()
				done=1




/*

The chime of a clock brought me back from my senses
It gave no time to dwell on these latest offenses
For the song had returned, and with it, my breath
As it told me that theirs was a clockwork death:
One finely precise tick and
One tiny precious tock that
Somehow made a difference in
Some huge fantastic clock where
The rhythm still remained while
The world stayed quite the same and
The music kept on playing as though
Nothing ever stopped.

runtime error: Cannot execute null.Blend().
proc name: New (/obj/TimeWeatherControl/New)
*/