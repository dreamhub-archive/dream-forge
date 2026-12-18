
mob
	var/tmp/list/enemies[]=list()
	var/tmp/list/allies[]=list()
	var/tmp/list/combatqueue[]=list()
	var/tmp/mob/combat
	var/tmp/combatspeed=3
	var/tmp/combatlast=0
	var/tmp/incombat=0
	var/tmp/def/ability/Stance/stance


	EventCycle(world_time)
		..()
		if(tmpmisc["yielding"])
			return
		var/vv=combatspeed
		if(combatqueue.len&&world_time>combatlast&&technique)
			if(!HasStatusEffect("Prone")&&!HasStatusEffect("Stunned"))
				incombat=1
				// Perform actions from the combat queue, then Dequeue()
				var/list/Act=combatqueue[1]
				var/action=0
				var/Action=Act[1]
				var/dequeue=1
				if(istype(Action,/def/ability/Attack))
					// Check for other things that could prevent you from attacking any of these guys
					// Like stealth?
					var/startdir=0
					var/enddir=0
					var/mob/list/potentialtargs=enemies&realview(1,src)
					if(potentialtargs.len>0)
						vv=10
						var/target=pick(potentialtargs)
						enddir=get_dir(src,target)
						// Pick up with enddir testing tomorrow.
						while(target&&!enddir&&potentialtargs.len>0)
							potentialtargs-=target
							if(potentialtargs.len)
								target=pick(potentialtargs)
								enddir=get_dir(src,target)
							else
								target=null
						if(target&&enddir)
							// Assess threat and account for multiple enemies at some point
							// Get attack type preference from technique

							var/def/ability/Ability=technique.getRandAttack(src)
							if(stance&&stance.attacktypes)
								Ability=stance.getRandAttack(src)
							if(Ability)
								startdir=getStartFromAngle(enddir,Ability.actualangle,pick(0,1))
								vv=Ability.Use(src,startdir,enddir,,auto=1)
								//vv=Ability:time+attackspeed+technique.speed
								action=1
				else if(istype(Action,/def/ability))
					vv=Action:Use(src,Act[2],Act[3])
					action=1
					dequeue=Action:done
				else if(istype(Action,/obj/skill/technique))
					Action:Use(src)
					vv=10 // Change this later to reflect improvement in skill
					action=1
				if(dequeue)
					Dequeue(1,1)
				if(stance)
					stance.Main(src)

				for(var/def/ability/AB in tmpmisc["abilitiesinuse"])
					if(AB.duration>0)
						AB.Maintenance(src,action)

				// Add another action to the queue if it is otherwise empty
				if(!combatqueue.len&&length(enemies&realview(1,src)))
					var/def/ability/Attack=locate("ability_attack")
					Attack:Enqueue(src,0,0,0,0)
				combatlast=world_time+vv
				if(!dequeue)
					FlickQueue(0)
				else
					FlickQueue(vv)

		else if(incombat&&world_time>combatlast+vv)
			// If no actions are prepared, but we are in combat, first check that there are enemies nearby
			if(!enemies.len)
				incombat=0

			else
				// So we are still in combat; do an appropriate action here
				// Like swing at a nearby enemy (just queue up a general attack action
				//if(istype(Action,/def/ability/Basic))
				if(length(enemies&realview(1,src)))
					var/def/ability/Action=locate("ability_attack")
					Action:Enqueue(src,0,0,0,0)

