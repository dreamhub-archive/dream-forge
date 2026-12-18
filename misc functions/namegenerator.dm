mob/proc/namegenerator()
	name=race //this is so the following while statement will always work first time around
	while(locate(name))
		if(gender=="female")
			name=pick("Dora","Kate","Catherine","Jessica","Jessie",\
			"Brittany","Jennifer","Jenny","Kara","Dorothy","Ellen","Elen",\
			"Helen","Hellen","Helene","Tyra","Laura","Ariel","Rachel","Mary",\
			"Joan","Lilian","Anne","Annabell","Faye","Fay","Ayra","Lucy")
		else
			name=pick("James","Theo","Talon","Duke","Jake",\
			"Darren","Weston","Kevin","Andrew","Aaron","Yorik",\
			"Belvar","Quentin","Brad","Adam","Joshua","Joseph","Clinton",\
			"Cedric","Edwin","Randal","John","Kenneth","Murdock","Alexander",\
			"Fredrick","Theodore","William","Daimon","Jamison","Oliver",\
			"Will","Chester","Gregor","Gregert","Maxwell","Garis",\
			"Samuel","Jasper","George","Edgar","Richard","Derek",\
			"Jeremy","Denis","Thomas","Warren","Marion","Dean",\
			"Darcy","Tyrus","Gill","Darus","Brom")
		name+=" "
		name+=pick("Woodston","Mastersly","Buckston","Miller",\
		"Wilton","Welyck","Ridly","Redison","Halif","Coulten","Wrel","Drellin",\
		"Deneake","Warner","Reuan","Kenford","Smith","Liquer","Kale")
	return name