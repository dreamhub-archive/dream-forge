proc/realview(d,c)
	var/list/l=view(d,c)
	var/list/L[]=list()
	if(!d) l=c:loc
	for(var/mob/m in l)
		if(m:GetFloor()==c:GetFloor())
			L+=m
	return L
proc/referppl(msg,d,c,spaces=1)
	var/list/L=list()
	var/closest=15
	for(var/mob/m in realview(d,c))
		var/list/l=list()
		l=text2list2(m.name)
		if(wordmatrix["[ckey(m.job)]"])
			for(var/v in wordmatrix["[ckey(m.job)]"])
				l+=v // Was text2list2(v)
		for(var/v in l)
			if(findtext(msg,(spaces?" [v]":v))) // Changed this.
				if(!(m in L))
					if(get_dist(c,m)<closest)
						closest=get_dist(c,m)
						L.Insert(1,m)
					else
						L+=m
				break
	return L
proc/referpplold(msg,d,c)
	var/list/L=list()
	for(var/mob/m in realview(d,c))
		var/list/l=list()
		l=text2list2(m:name)
		l+=text2list2(m:job)
		for(var/v in l){if(findtext(msg,v)){if(!(m in L)){L+=m}break}}
	return L

proc/speakview(d,c,lang)
	var/list/l=realview(d,c)
	for(var/mob/m in l)
		if(!(lang in m:misc["languages"]))
			l-=m
	return l
proc/FindInText(msg,txt)
	if(findtext(lowertext(msg),lowertext(txt)))
		return 1
	return 0
proc/filterpunctuation(txt)
	var/begin=1
	while(1&&begin<length(txt)-1)
		var/t=findtext(txt,".",begin)
		var/large=0
		if(!t||(findtext(txt,",",begin)<t&&findtext(txt,",",begin)>0)) t=findtext(txt,",",begin)
		if(!t||(findtext(txt,"!",begin)<t&&findtext(txt,"!",begin)>0)) t=findtext(txt,"!",begin)
		if(!t||(findtext(txt,"?",begin)<t&&findtext(txt,"?",begin)>0)) t=findtext(txt,"?",begin)
		if(!t||(findtext(txt,"-",begin)<t&&findtext(txt,"-",begin)>0)) t=findtext(txt,"-",begin)
		if(!t||(findtext(txt,";",begin)<t&&findtext(txt,";",begin)>0)) t=findtext(txt,";",begin)
		if(!t||(findtext(txt,"(",begin)<t&&findtext(txt,"(",begin)>0)) t=findtext(txt,"(",begin)
		if(!t||(findtext(txt,")",begin)<t&&findtext(txt,")",begin)>0)) t=findtext(txt,")",begin)
		if(!t||(findtext(txt,"\[",begin)<t&&findtext(txt,"\[",begin)>0)) t=findtext(txt,"\[",begin)
		if(!t||(findtext(txt,"]",begin)<t&&findtext(txt,"]",begin)>0)) t=findtext(txt,"]",begin)
		if(!t||(findtext(txt,"{",begin)<t&&findtext(txt,"{",begin)>0)) t=findtext(txt,"{",begin)
		if(!t||(findtext(txt,"}",begin)<t&&findtext(txt,"}",begin)>0)) t=findtext(txt,"}",begin)
		if(!t||(findtext(txt,"[html_encode("\"")]",begin)<t&&findtext(txt,"[html_encode("\"")]",begin)>0)){large=1;t=findtext(txt,"[html_encode("\"")]",begin)}
		if(!t||(findtext(txt,"[html_encode("\'")]",begin)<t&&findtext(txt,"[html_encode("\'")]",begin)>0)){large=1;t=findtext(txt,"[html_encode("\'")]",begin)}
		if(t)
			if(large)
				txt="[copytext(txt,1,t)][copytext(txt,t+5,0)]" // Large ones are stripped entirely right now
			else
				txt="[copytext(txt,1,t)] [copytext(txt,t,t+1)] [copytext(txt,t+1,0)]"
				begin=t+2
		else
			return txt

// text2list leaves a space after each element in the list.
/*proc/text2list(txt)
	var/list/words[]=list()
	var/l
	txt+=" "
	while(lentext(txt)>1)
		words+=copytext(txt,1,1+findtext(txt," ",1,0))
		l=words.len
		txt=copytext(txt,lentext(words[l])+1,lentext(txt)+1)
	return words*/

// text2list2 does not leave a space after each element.
proc/text2list2(txt)
	var/list/words[]=list()
	var/l
	txt+=" "
	while(lentext(txt)>1)
		words+=copytext(txt,1,findtext(txt," ",1,0))
		l=words.len
		txt=copytext(txt,lentext(words[l])+2,lentext(txt)+1)
	return words
proc/text2num2(txt)
	var/n=1
	var/num=0
	while(n<lentext(txt)&&!num)
		num=text2num(copytext(txt,n))
		n++
	for(var/v in nummatrix)
		if(findtext(txt,v))
			num+=nummatrix["[v]"]
	return num
proc/wordfinder(txt,category)
	for(var/vv in wordmatrix[category])
		if(findtext(txt,vv))
			return vv
proc/dirbreakdown(n)
	var/list/l[]=list()
	if(n in list(1,2,4,8)){l+=n}
	else if(n==3){l+=1;l+=2}
	else if(n==5){l+=1;l+=4}
	else if(n==6){l+=2;l+=4}
	else if(n==7){l+=1;l+=2;l+=4}
	else if(n==9){l+=1;l+=8}
	else if(n==10){l+=2;l+=8}
	else if(n==11){l+=1;l+=2;l+=8}
	else if(n==12){l+=4;l+=8}
	else if(n==13){l+=1;l+=4;l+=8}
	else if(n==14){l+=2;l+=4;l+=8}
	else if(n==15){l+=1;l+=2;l+=4;l+=8}
	return l

// fixText() takes a string and makes it look "normal"; I use it for parsing certain things to strip excess spaces and such.
proc/fixText(txt)
	var/v=""
	var/list/L=text2list2(txt)
	var/n=1
	while(n<=L.len)
		if(L[n]==" "||L[n]=="")
			n++
		else
			v+=L[n]
			n++
			if(n<=L.len) v+=" "
	return v

proc/capitalize(txt)
	var/t=uppertext(copytext(txt,1,2))+copytext(txt,2)
	return t

proc/FindBest(msg,list/L)
	var/closest=0
	var/longest=0
	var/Ret
	for(var/ii in L)
		var/current=0
		var/list/l=list()
		l=text2list2(ii)
		for(var/jj in l)
			if(findtext(msg,jj))
				current++
				if((current/l.len)>closest||((current/l.len)==closest&&l.len>longest))
					closest=(current/l.len)
					longest=l.len
					Ret=ii
	return Ret

proc/pickweight(list/L)    // make this global
  var/total = 0
  var/item
  for(item in L)
    if(!L[item]) L[item] = 1    // if we didn't set a weight, call it 1
    total += L[item]
  total=rand(1, total)
  for(item in L)
    total-=L[item]
    if(total <= 0) return item
  return null   // this should never happen, but it's a fallback
