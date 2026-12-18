mob/proc
	TipText(topic,obj/object)
		var/msg
		switch(topic)
			if("Communicating")
				topic="Communicating With NPCs"
				msg="You have just focused on an NPC.  You can focus on a different character either by clicking \
				them, or by greeting them: \"\[greeting\], \[name\]!\"  Most characters will respond to a variety of keywords and \
				synonyms; to ease confusion, the game will assume you are speaking to whomever you are focused upon. \
				For more detailed help and commands, use the tip cursor to select NPCs of different occupations."
			if("Wenches")
				msg="This is a wench; ask for a menu."

			if("Welcome!")
				msg="Welcome to the Dream Forge project!  The goal of this project is to bring \
				<a href=http://209.20.77.17/lrwiki/index.php?title=Main_Page>the Lost Realm</a> to life.  \
				The game is still in alpha stages and is missing many key features; it is, however, \
				well-equipped for RP.  <a href=http://209.20.77.17/lrwiki/index.php?title=Game_Guide>The Guide</a> \
				should help you get started.  Unfortunately, our forums are down at the moment, but if you need further assistance, feel free to ask other \
				players for help.  Your comments and suggestions \
				are also welcome!"
		HelpDisplay(topic,msg,)


