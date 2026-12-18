mob/proc/maxHealth()
	return 100+(attribute["constitution"]-40)+(attribute["strength"]-40)
mob/proc/maxStamina()
	return 1000+(attribute["constitution"]-40)+(attribute["dexterity"]-40)
mob/proc/maxIntox()
	return (100+(attribute["constitution"]-40)+(attribute["luck"]-40))*(1+0.1*getSkillLevel("MithAlc")) // Add AM skill here
mob/proc/sereneThresh() // Max is serene, min is enraged
	return min(80-(attribute["personality"]-40)-(attribute["intelligence"]-40),75)
mob/proc/enragedThresh() // Max is serene, min is enraged
	return max(40-(attribute["constitution"]-40)-(attribute["intelligence"]-40)+(attribute["strength"]-40),25)
mob/proc/offbalanceThresh()
	return min(80+(attribute["dexterity"]-40)+(attribute["awareness"]-40),95)
mob/proc/mobileThresh()
	return min(offbalanceThresh()-10,offbalanceThresh()-(attribute["dexterity"]-40)+(attribute["awareness"]-40))
mob/proc/plantedThresh()
	return max(5+(attribute["constitution"]-40)+(attribute["strength"]-40),25)

mob/proc/incComposure(nn)
	misc["composure"]+=nn
	if(misc["composure"]>100) misc["composure"]=100
	if(misc["composure"]<0) misc["composure"]=0
	updateComposure()
mob/proc/updateComposure()
	if(client)
		var/HUD/meter/composure/SM = locate() in client.screen
		if(SM)
			SM.Meter(src)
	if(misc["composure"]>sereneThresh()+20)
		AddStatusEffect("Serene")
	else if(misc["composure"]>sereneThresh())
		AddStatusEffect("Calm")
	else if(misc["composure"]<enragedThresh()-20)
		AddStatusEffect("Enraged")
	else if(misc["composure"]<enragedThresh())
		AddStatusEffect("Angered")
	else
		AddStatusEffect("Indifferent")

mob/proc/incBalance(nn)
	nn *= (1 - tmpmisc["balanceres"])
	misc["balance"]+=nn
	if(misc["balance"]>100) misc["balance"]=100
	if(misc["balance"]<0) misc["balance"]=0
	updateBalance()
mob/proc/updateBalance()
	if(client)
		var/HUD/meter/balance/SM = locate() in client.screen
		if(SM)
			SM.Meter(src)
	if(misc["balance"]>offbalanceThresh())
		AddStatusEffect("Off-Balance")
	else if(misc["balance"]>mobileThresh())
		AddStatusEffect("Mobile")
	else if(misc["balance"]<plantedThresh())
		AddStatusEffect("Planted")
	else if(misc["balance"]<plantedThresh()+20)
		AddStatusEffect("Firm")
	else
		AddStatusEffect("Stable")

mob/proc/incStamina(nn)
	if((misc["stamina"]<maxStamina()&&nn>0)|| \
		((misc["stamina"]>0)&&nn<0))
		misc["stamina"]+=nn
		updateStamina()
mob/proc/updateStamina()
	if(client)
		var/HUD/meter/stamina/SM = locate() in client.screen
		if(SM)
			SM.Meter(src)
	if(misc["stamina"]>maxStamina()*0.9)
		AddStatusEffect("Fresh")
	else if(misc["stamina"]>maxStamina()*0.70)
		AddStatusEffect("Ready")
	else if(misc["stamina"]>maxStamina()*0.50)
		AddStatusEffect("Winded")
	else if(misc["stamina"]>maxStamina()*0.25)
		AddStatusEffect("Tired")
	else if(misc["stamina"]>0)
		AddStatusEffect("Ragged")
	else
		AddStatusEffect("Collapsed")

mob/proc/incHealth(n)
	if((misc["health"]<maxHealth()&&n>0)|| \
		((misc["health"]>0)&&n<0))
		misc["health"]+=n
		updateHealth()
mob/proc/updateHealth()
	if(client)
		var/HUD/meter/health/SM = locate() in client.screen
		if(SM)
			SM.Meter(src)
	if(misc["health"]>maxHealth()*0.98)
		AddStatusEffect("Healthy")
	else if(misc["health"]>maxHealth()*0.90)
		AddStatusEffect("Scratched")
	else if(misc["health"]>maxHealth()*0.70)
		AddStatusEffect("Wounded")
	else if(misc["health"]>maxHealth()*0.50)
		AddStatusEffect("Bloody")
	else if(misc["health"]>maxHealth()*0.25)
		AddStatusEffect("Crippled")
	else
		AddStatusEffect("Dying")

mob/proc/incStealth(nn)
	misc["stealth"]+=nn
	if(misc["stealth"]>100) misc["stealth"]=100
	if(misc["stealth"]<0) misc["stealth"]=0
	updateStealth()
mob/proc/updateStealth()
	if(client)
		var/HUD/meter/stealth/SM = locate() in client.screen
		if(SM)
			SM.Meter(src)
	if(misc["stealth"]>80)
		AddStatusEffect("Obvious")
	else if(misc["stealth"]>50)
		AddStatusEffect("Visible")
	else if(misc["stealth"]>30)
		AddStatusEffect("Obscured")
	else if(misc["stealth"]>10)
		AddStatusEffect("Hidden")
	else
		AddStatusEffect("Invisible")


mob/proc/getComposure()
	return misc["composure"]
mob/proc/getBalance()
	return misc["balance"]
mob/proc/getStamina()
	return misc["stamina"]
mob/proc/getHealth()
	return misc["health"]


