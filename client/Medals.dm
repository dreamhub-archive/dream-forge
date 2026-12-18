proc
	setMedal(title, ckey, mob/MM, rem)
		if(MM && MM.client && MM.client.settings[title] != 1)
			if(!ckey)
				ckey=MM.ckey
			if(!ckey)
				return 0
			if(rem)
				MM.client.settings[title]=0
				world.ClearMedal(title, ckey, "LostRealm.DreamForge", "NoPeeky")
			else if(!MM.client.settings[title])
				MM.client.settings[title]=1
				world << "<b>[MM] has unlocked \"[title]\"!"
				world.SetMedal(title, ckey, "LostRealm.DreamForge", "NoPeeky")
