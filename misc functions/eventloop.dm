var/global/GameController/GameController
datum/proc/EventCycle(world_time)
GameController
	var/tmp
		cycle_delay = 1
		cycle_active = 1
		list/_event_cycle_receivers
		list/_infrequent_event_receivers
		list/_occasional_event_receivers
	New()
		if (!_event_cycle_receivers)
			_event_cycle_receivers = new()
			_infrequent_event_receivers = new()
			_occasional_event_receivers = new()
			spawn()
				EventCycle()
		return ..()
	proc
		AddReceiver(receiver,occasional=1)
			if(occasional==3)
				_occasional_event_receivers += receiver
			else if(occasional==2)
				_infrequent_event_receivers += receiver
			else
				_event_cycle_receivers += receiver
			return
		RemoveReceiver(receiver)
			_event_cycle_receivers -= receiver
			return
	EventCycle()
		if (cycle_active)
			var/world_time = round(world.time)
			var/receiver
			for (receiver in _event_cycle_receivers)
				if (receiver)
					receiver:EventCycle(world_time)
			if(!(world_time%5))
				for (receiver in _infrequent_event_receivers)
					if (receiver)
						receiver:EventCycle(world_time)
			if(!(world_time%6000))
				for (receiver in _occasional_event_receivers)
					if(receiver)
						receiver:EventCycle(world_time)
		// Give up control and call self next tick.
		spawn(cycle_delay)
			EventCycle()
	Write()
		return 0

mob
	var/tmp
		base_event_cycle = 1
	New()
		var/result = ..()
		spawn(50)
			GameController.AddReceiver(src,base_event_cycle)
		return result

	Del()
		GameController.RemoveReceiver(src)
		..()
