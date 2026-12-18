/*material //need to alter the worth of each material as a proportion; the worth of the
	//item being multiplied by the worth of the material it is made of
	var/mindmg
	var/maxdmg
	var/armor
	var/pri_clr
	New(){tag="[type]"}
	leather{pri_clr="brown"}
	bronze{pri_clr="bronze";armor=1}
	iron{pri_clr="dark gray";mindmg=1;maxdmg=1;armor=1}
	steel{pri_clr="gray";mindmg=2;maxdmg=2;armor=2}
	silver{pri_clr="silver";mindmg=3;maxdmg=2;armor=3}
	shatyr{pri_clr="black";armor=3}
	orsinic{pri_clr="red";mindmg=5;maxdmg=5;armor=4}
	gold{pri_clr="gold";mindmg=1;maxdmg=1;armor=3}
	fresorium{pri_clr="cyan";mindmg=5;maxdmg=5;armor=4}
	Dark_Radiance{pri_clr="black";mindmg=6;maxdmg=6;armor=5}*/

// color, armor, damage, speed, value, mods
var/global/list/materials[]=list()
var/global/list/materialmods[]=list()
proc/BuildMaterials()
	var/list/ll = list("Color" = "brown", "Armor" = 1, "Damage" = 0, "Speed" = 0, "Value" = 1)
	materials["leather"] = ll

	ll = list("Color" = "dark gray", "Armor" = 1.5, "Damage" = 0, "Speed" = 2, "Value" = 1)
	materials["iron"] = ll
	ll = list("Swing" = 1, "Sweep" = 2, "Chop" = 2)
	materialmods["iron"] = ll

	ll = list("Color" = "gray", "Armor" = 2, "Damage" = 1, "Speed" = 1, "Value" = 1.25)
	materials["steel"] = ll

	ll = list("Color" = "silver", "Armor" = 1.5, "Damage" = 0, "Speed" = 1, "Value" = 1.5)
	materials["silver"] = ll
	ll = list("Thrust" = 1, "Swipe" = 1)
	materialmods["silver"] = ll

	ll = list("Color" = "black", "Armor" = 1.5, "Damage" = 0, "Speed" = 0, "Value" = 1.75)
	materials["shatyr"] = ll
	ll = list("Thrust" = 1, "Swipe" = 1)
	materialmods["shatyr"] = ll

	ll = list("Color" = "dark brown", "Armor" = 1.5, "Damage" = 0, "Speed" = 1, "Value" = 1)
	materials["bronze"] = ll

	ll = list("Color" = "red", "Armor" = 2, "Damage" = 1, "Speed" = 2, "Value" = 1.75)
	materials["orsinic"] = ll

	ll = list("Color" = "cyan", "Armor" = 2, "Damage" = 1, "Speed" = 3, "Value" = 1.75)
	materials["fresorium"] = ll
