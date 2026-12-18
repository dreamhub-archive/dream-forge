#define DEBUG

#define FAINT 1
#define WEAK 2
#define MILD 3
#define SUBSTANTIAL 4
#define STRONG 5
#define OVERWHELMING 6

#define VERYCOMMON 1
#define COMMON 2
#define UNCOMMON 3
#define RARE 4

#define VERYEASY 1
#define EASY 2
#define NORMAL 3
#define DIFFICULT 4
#define HARD 5
obj/furniture
obj/G/raw/ingredient
	stackable = 1
	amount = 1
	worth = 2
	var/tmp
		list/physicalprops[]=list()
		list/statusprops[]=list()
		difficulty = VERYEASY
		rarity = COMMON
	proc/GetDifficulty(mob/MM)
		return max(1,round(difficulty-(MM.getSkillLevel("Alchemy")/3)))
	Move(NewLoc,d,flag,num)
		if(istype(loc,/PC)&&num>=amount)
			loc:RemIngredient(0,src)
		..()
	Del()
		if(istype(loc,/PC))
			loc:RemIngredient(0,src)
		..()
	MouseDrop(obj/over,sloc,oloc,sctrl,octrl,params)
		if(octrl=="C_potions.ingredients")
			// Add to a potion
			usr:AddIngredient(src)
			return

		else if(sctrl=="C_potions.ingredients")
			var/list/paramlist=params2list(params)
			usr.RemIngredient(text2num(copytext(paramlist["drag-cell"],3,4)))
			return

		..()


mob/verb/MixPotion()
	if(tmpmisc["Ingredient1"])
		var/code
		var/list/ingredients=list()
		var/list/rawingredients=list()
		var/totaldifficulty
		var/obj/G/vessel/FinalContainer

		for(var/vv = 1 to 5)
			var/obj/G/raw/ingredient/II = tmpmisc["Ingredient[vv]"]
			if(II)
				ingredients+="[II.type]"
				BubbleSort(ingredients)
				if(!(II in rawingredients))
					rawingredients+=II
				if(II.amount < II.GetDifficulty(usr))
					// Not enough crap, fail!
					return
		// Figure out code
		for(var/vv = 1 to ingredients.len)
			var/ss=ingredients[vv]
			code+="[ss];"

		// Find vessel
		for(var/obj/G/vessel/Potential in src)
			if(Potential.contains == locate("liquid_[code]") && Potential.amnt < Potential.maxamnt)
				FinalContainer = Potential
				break
		if(!FinalContainer)
			for(var/obj/G/vessel/Potential in src)
				if(Potential.amnt == 0 && Potential.maxamnt >= 1)
					FinalContainer = Potential
					break
		if(!FinalContainer)
			// No suitable container; fail!
			src << "You need a suitable vessel for the result."
			return
		for(var/obj/G/raw/ingredient/II in rawingredients)
			II.RemoveAmnt(II.GetDifficulty(usr))
			totaldifficulty+=II.GetDifficulty(usr)
		usr.incSkill("Alchemy",totaldifficulty/5,500)

		BuildPotion(code)
		FinalContainer.Fill(code,FinalContainer.amnt+1)
		UpdatePotions()
proc/BuildPotion(code)
	var/def/liquid/potion/PP = new()
	var/codecopy=code
	var/totalparts = 0
	var/list/physicalprops = list()
	var/list/colorparts = list()
	var/description
	var/mostcolor = "green"
	var/mostcoloramnt = 0
	while(findtext(codecopy,";"))
		var/ii = text2path(copytext(codecopy,1,findtext(codecopy,";")))
		codecopy=copytext(codecopy,findtext(codecopy,";")+1)
		var/obj/G/raw/ingredient/II = new ii()
		if(!II)
			// Move on, because this isn't an ingredient!
			continue
		for(var/vv in II.statusprops)
			if(PP.statusprops[vv])
				PP.statusprops[vv]+=(PP.statusprops[vv]+II.statusprops[vv])*0.25
			PP.statusprops[vv]+=II.statusprops[vv]
		for(var/vv in II.physicalprops)
			if(!physicalprops[vv])
				physicalprops[vv]=II.physicalprops[vv]
			else
				physicalprops[vv][2]++
		colorparts[II.pri_clr]++
		if(colorparts[II.pri_clr] > mostcoloramnt)
			mostcolor = II.pri_clr
			mostcoloramnt = colorparts[II.pri_clr]
		totalparts++

	// Do one more for loop to check for statusprops that are no longer substantial enough for product
	if(!totalparts) return
	for(var/vv in PP.statusprops)
		PP.statusprops[vv]-=totalparts-1
		if(abs(PP.statusprops[vv])<5)
			PP.statusprops.Remove(vv)
		else
			PP.statusprops[vv] = round(PP.statusprops[vv])
	var/nn=0

	// Determine physical properties
	PP.Color(mostcolor)
	for(var/vv in colorparts)
		if(vv!=mostcolor)
			PP.Mix(vv)

	description = "This vessel contains \a [PP.pri_clr] liquid with a"
	for(var/vv in physicalprops)
		if(physicalprops[vv])
			var/descriptor="faint"
			if(physicalprops[vv][2] >= OVERWHELMING)
				descriptor="overwhelming"
			else if(physicalprops[vv][2] >= STRONG)
				descriptor="strong"
			else if(physicalprops[vv][2] >= SUBSTANTIAL)
				descriptor="clear"
			else if(physicalprops[vv][2] >= MILD)
				descriptor="mild"
			else if(physicalprops[vv][2] >= WEAK)
				descriptor="weak"
			if(physicalprops.len>2&&nn>0)
				description+=", "
				if(nn==length(physicalprops))
					description+="and"
			else if(nn==length(physicalprops)-1&&physicalprops.len>1)
				description+=" and"
			description+=" [descriptor] [physicalprops[vv][1]]"
			//physicalprops-=vv
			nn++

	PP.name = "\A [PP.pri_clr] liquid"
	PP.desc=description+"."
	PP.Code(code)


mob/proc/UpdatePotions(on = 1)
	if(!client) return 0
	if(on)
		for(var/vv = 1 to 5)
			var/obj/O = tmpmisc["Ingredient[vv]"]
			if(O)
				var/amnt=(vv%2)*2
				winset(src, "ingredients", "style='body{background-color:#[amnt][amnt][amnt];}'")
				src<<output(O, "ingredients:1,[vv]")
				src<<output("[O:suffix] units = [round(O:amount/O:GetDifficulty(src))] parts", "ingredients:2,[vv]")
			else
				winset(src, "ingredients", "cells=2x[vv-1]")  // cut off any remaining cells
				break
		UpdateInventory()
	else
		del tmpmisc["Ingredients"]
mob/proc/UpdateCrafting(txt)
	if(!client) return 0
	if(txt=="alchemy")
		winset(src, "C_base.Craftingchild", "top=C_potions")
		UpdatePotions(1)
	else
		winset(src, "C_base.Craftingchild", "top=C_generic")
mob/proc/AddIngredient(obj/OO)
	if(OO in src)
		for(var/vv=1 to 5)
			if(tmpmisc["Ingredient[vv]"] && istype(tmpmisc["Ingredient[vv]"],OO.type))
				return
		for(var/vv=1 to 5)
			if(!tmpmisc["Ingredient[vv]"])
				tmpmisc["Ingredient[vv]"]=OO
				break
		UpdatePotions()

mob/proc/RemIngredient(index=0,obj/OO)
	var/swapout=0
	for(var/vv=1 to 5)
		if(tmpmisc["Ingredient[vv]"]==OO||vv == index)
			swapout++
		tmpmisc["Ingredient[vv]"]=tmpmisc["Ingredient[vv+swapout]"]
	UpdatePotions()

proc/GetGCF(list/LL,max)
	for(var/vv = max;vv>=2;vv--)
		var/found = 1
		for(var/xx in LL)
			if((xx%vv)!=0)
				found = 0
				break
		if(found)
			return vv
	return 1