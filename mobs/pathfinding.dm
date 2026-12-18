#define PATHNODE_LIMIT 450

world/loop_checks=0

//var/global/list/accessibleTurfs[]=list()
var/global/list/Keys[]=list()
var/global/list/searchingpaths[]=list()
var/global/list/stairchanges[]=list()
var/global/list/floorchanges[]=list()
var/global/list/movecosts[]=list()
PF
	Fake_Turf
		var/tmp
			floor
			cost=1
			condition
			x
			y
			z
			slope=0
			stopdirs=0
			//turf/loc
		New(turf/L,fl,co=1,cond,sl=0)
			//loc=L
			x=L.x
			y=L.y
			z=L.z
			floor=fl
			//cost=co
			condition=cond
			slope=sl
			tag="FT_[x];[y];[z];[fl];[condition]"
		proc/GetFloor()
			return floor
	Node
		var
			turf/loc
			floor
			G=0
			H=0
			PF/Node/parent
			dir
			cond=""
			cost
		New(turf/t,Fl,Ge=0,He=0,d=0,PF/Node/par,co)
			loc=t
			floor=Fl
			G=Ge
			H=He
			if(co)
				cost=co
			else if(movecosts["[loc:x],[loc:y],[loc:z],[Fl]"])
				cost=movecosts["[loc:x],[loc:y],[loc:z],[Fl]"]

			if(par)
				parent=par
				cond=parent.cond
				G=parent.G+10*cost
				dir=d
		proc/setParent(PF/Node/par,d=0)
			parent=par
			G=parent.G+10
			dir=d


	Path
		var/tmp
			list
				Open=list()
				Closed=list()
				Path=list()
				AllNodes=list()
			Cost=1
			Nodes=0
			Step=1
		proc
			Open(PF/Node/N)
				if(!AllNodes["f[N.floor]x[N.loc.x]y[N.loc.y]z[N.loc.z]d[N.cond]"])
					Open+=N
					AllNodes["f[N.floor]x[N.loc.x]y[N.loc.y]z[N.loc.z]d[N.cond]"]=N
			Close(PF/Node/N)
				if(AllNodes["f[N.floor]x[N.loc.x]y[N.loc.y]z[N.loc.z]d[N.cond]"] in Open)
					Closed+=N
					Open-=N
		//Del()
		//	for(var/v in AllNodes)
		//		if(AllNodes[v]


mob/var/tmp/PF/Path/Path
map/var/tmp/reflective=0
map
	var/tmp/cost=1
	var/tmp/slope=0
proc
	SetAccess(D,X,Y,Z,F,targ,C=null) // Fix stairs and temp floors (use fake turf)
		var/turf/T=locate(X,Y,Z)
		var/Awasnew=0
		if(C=="fromstairs"||C=="stairs")
			Awasnew=1
			C=null
		if(!T) return
		var/atom/A=locate("FT_[X];[Y];[Z];[F];[C]")
		if(!A&&C)
			if(C=="tmp") C=""
			A=locate("FT_[X];[Y];[Z];[F];[C]")
			if(!A)
				A=new /PF/Fake_Turf(T,F,1,C,0)
				Awasnew=1
				if(C=="stairs")
					A:stopdirs=15
		if(!A&&T.GetFloor()==F)
			A=T
		else if(!A)
			for(var/map/M in T)
				if(M.GetFloor()==F)
					A=M
					break
		if(!A)
			A=new /PF/Fake_Turf(T,F,1,C,0)
			Awasnew=1
		if(A)
			if(!targ)
				A:stopdirs|=D
			else if(A:stopdirs&D!=D||Awasnew||A:slope)
				A:stopdirs&=~D
				if(get_dir(T,targ) in list(5,10))
					A:slope=1
				else if(get_dir(T,targ) in list(6,9))
					A:slope=2
		if(targ)
			if(istype(targ,/map)||istype(targ,/turf/map))
				if(targ:cost!=1)
					movecosts["[targ:x],[targ:y],[targ:z],[F]"]=targ:cost


		//accessibleTurfs["[D];[Z];[F];[Y%50]"]["x[X]y[Y][C]"]=T
	IsAccessible(atom/A,F,C=null)
		for(var/v in list(1,2,4,8))
			var/turf/T=get_step(A,turn(v,180))
			var/atom/Ret=GetAccess(v,T.x,T.y,T.z,F,C)
			if(Ret)
				return Ret
		return null
	GetAccess(D,X,Y,Z,F,C=null)
		var/atom/FT=MapChange["[D];[X];[Y];[Z];[F]"]
		if(FT)
			if(!isturf(FT))
				FT=FT.loc
			return FT
		if(!FT)
			FT=locate("FT_[X];[Y];[Z];[F];[C]")
		if(!FT)
			FT=locate(X,Y,Z) //=locate("FT_[X];[Y];[Z];[F];[C]")
		if(FT.GetFloor()!=F)
			for(var/map/M in FT)
				if(M.GetFloor()==F)
					FT=M
					break
			if(isturf(FT)) FT=null
		if(FT&&(FT:stopdirs&D)!=D)
			var/turf/T
			if(!FT:slope||(D in list(1,2))) T=get_step(locate(X,Y,Z),D)
			else
				if(FT:slope==1)
					if(D==4&&C=="stairs")
						T=get_step(locate(X,Y,Z),5) // There might be problems with slopes...
					else if(D==8)
						T=get_step(locate(X,Y,Z),10)
				else if(FT:slope==2)
					if(D==8&&C=="stairs")
						T=get_step(locate(X,Y,Z),9)
					else if(D==4)
						T=get_step(locate(X,Y,Z),6)
			if(!T) T=get_step(locate(X,Y,Z),D)
			return T
		return null
		//return accessibleTurfs["[D];[Z];[F];[Y%50]"]["x[X]y[Y][C]"]
	PF_Accessible(Z,F,X,Y,condition)
		var/list/orig_locs[]=list()
		for(var/n in list(1,2,4,8))
			orig_locs["[n]"]=GetAccess(n,X,Y,Z,F,condition)//accessibleTurfs["[n];[Z];[F];[Y%50]"]["x[X]y[Y][condition]"]
		return orig_locs

	PF_Assess(atom/A,atom/start,atom/targ,floor1,floor2,lastz,list/weighz)
		var/F=get_dist(A,start)*10
		var/G=abs(A.x-targ:x)*10
		G+=abs(A.y-targ:y)*10
		G+=abs(floor1-floor2)*10
		return F+G

atom/movable/proc/CanEnterTurf(turf/destination)
	if (destination.Enter(src))
		return 1
	return 0
mob/proc
	// StepTowards is called directly from the mob's AI
	// M is the atom to step towards, override=1 forces the proc to generate a new Path
	GetNextStepDir()
		if(Path&&Path.Path.len>0&&Path.Step)
			var/PF/Node/N=Path.Path[Path.Step]
			return N.dir
		else
			return 0
	StepTowards(atom/M,mindist=0,limit=10,override,dontstep=0)
		//if((misc["AI_WalkTo"]&&!override)||(("[tag];[M.tag]" in searchingpaths)&&!Path))
		//	return 1
		if(tmpmisc["repath"])
			tmpmisc["repath"]=0
			override=1
		if(Path&&Path.Path.len>0)
			var/PF/Node/N=Path.Path[1]
			if(N)
				if(N.loc.x!=M.x||N.loc.y!=M.y)
					override=1
				else if(N.floor!=M.GetFloor())
					override=1
					if(N.floor+1==M.GetFloor()&&ismob(M)&&M:misc["stairs"])
						override=0
			//else			// Might want this enabled later on
			//	N=Path[length(Path.Path)]
			//	if(N.loc!=loc||N.floor!=GetFloor())
			//		override=1
		if(override||!Path||!Path.Path||!Path.Path.len||Path.Step<=0)
			del Path

			Path=new /PF/Path()

			var/fl=GetFloor()
			var/condition=""
			if(misc["stairs"]) // Set stairs to true from the beginning
				condition="stairs"
				for(var/map/building/stairs/s in loc)
					if(s.floor2==fl&&s.movedir==misc["stairs"])
						fl=s.floor1
						break
				for(var/map/natural/slope/s in loc)
					if(s.floor2==fl&&s.movedir==misc["stairs"])
						fl=s.floor1
						break
			var/PF/Node/Start=new(loc,fl)
			Start.cond=condition
			Path.Open(Start)
			var/PF/Node/Final=PF_FindPath(M,Start,condition,mindist)
			if(!Final)
				return -1
			else
				var/n=1
				//while((Final.loc!=loc||(Final.floor!=GetFloor()&&(Final.floor+1!=GetFloor()||!misc["stairs"])))&&n<PATHNODE_LIMIT&&Final.parent)
				// This builds the actual path
				while(Final.parent&&n<PATHNODE_LIMIT)
					n++
					//Start=Final // unnecessary assignment?
					Path.Path+=Final
					Final=Final.parent
				Path.Step=length(Path.Path)
		if(Path.Step>0&&!dontstep)
			var/PF/Node/N=Path.Path[Path.Step]
			//var/PF/Node/final=Path.Path[1]
			// if(N&&N.loc==loc&&N.floor==GetFloor())
				// Path.step-- // I assume this is a JIC clause
			if(mindist>=length(Path.Path)) // Add more useful variables for distance control.
				// "close enough--within mindist"
				return 1
			Move(get_step(src,N.dir),N.dir)
			if(loc!=N.loc)
				tmpmisc["repath"]=1
			Path.Path-=Path.Path[Path.Step]
			Path.Step--
			return 0
		else
			// "out of steps"
			return 1
	PF_AddNode(atom/targ,PF/Node/N,possibilities,possibilitiess,v,condition)
		var/T
		var/fl=N.floor
		condition=N.cond

		if(stairchanges["f[fl]x[N.loc.x]y[N.loc.y]z[N.loc.z]d[v]c[condition]"]==-1)
			condition=""

		else if(stairchanges["f[fl]x[N.loc.x]y[N.loc.y]z[N.loc.z]d[v]c[condition]"]==1)
			condition="stairs"

		if(condition=="")
			T=possibilities["[v]"]
		else if(condition=="stairs")
			T=possibilitiess["[v]"]

		if(T)
			var/c=N.G
			var/c2=0
			c2+=abs(T:x-targ.x+offsetx["[T:z]:[targ.z]"])*10
			c2+=abs(T:y-targ.y+offsety["[T:z]:[targ.z]"])*10
			c2+=abs(fl-targ.GetFloor())*30

			//if(istype(T,/map/building/entrance_marker))
			//	fl=T:GetFloor()

			if(floorchanges["f[fl]x[N.loc.x]y[N.loc.y]z[N.loc.z]d[v]c[condition]"]) // Make map transitions use floorchanges
				fl=floorchanges["f[fl]x[N.loc.x]y[N.loc.y]z[N.loc.z]d[v]c[condition]"]
			if(!Path.AllNodes["f[fl]x[T:x]y[T:y]z[T:z]d[condition]"])
				// This is where accessibility could be rechecked (for moving objects)
				var/PF/Node/n=new(locate(T:x,T:y,T:z),fl,N.G,c2,v,N,0)
				n.cond=condition
				Path.Open(n)
				// reference: PF/Node/New(turf/t,Fl,Ge=0,He=0,d=0,PF/Node/par)
			else
				var/PF/Node/n=Path.AllNodes["f[fl]x[T:x]y[T:y]z[T:z]d[condition]"]
				if(n.G>c+10)
					n.setParent(N,v)

	PF_FindPath(atom/targ,PF/Node/N,condition,mindist)
		Path.Close(N)
		Path.Nodes++
		if(N.loc.z==targ.z&&N.loc.x==targ.x&&N.loc.y==targ.y&&(N.floor==targ.GetFloor()||(N.floor==targ.GetFloor()-1&&N.cond=="stairs")))
			//world << "Victory! [Path.AllNodes.len];[src];[x];[y];[z];[targ];[targ.x];[targ.y];[targ.z]"
			return N
		else if(Path.Nodes<PATHNODE_LIMIT)
			var/list/possibilities=PF_Accessible(N.loc.z,N.floor,N.loc.x,N.loc.y,"") // N.floor may not be right!!!
			var/list/possibilitiess=PF_Accessible(N.loc.z,N.floor,N.loc.x,N.loc.y,"stairs")
			for(var/vv in list(1,2,4,8))
				//world << "[Path.Nodes] looking;[vv];[N.floor];[condition]"
				PF_AddNode(targ,N,possibilities,possibilitiess,vv,condition)
			var/PF/Node/next
			for(var/PF/Node/n in Path.Open)
				if(!next||(n.G+n.H)<(next.G+next.H))
					next=n
			if(next)
				return PF_FindPath(targ,next,next.cond)
			else
				//world << "All possible paths have been exhausted"
				return null
		else
			//world << "PATHNODE LIMIT BREACHED! [Path.AllNodes.len];[src];[x];[y];[z];[targ];[targ.x];[targ.y];[targ.z]"
			return null

atom/proc/GetFloor()
	var/l=layer
	if(ismob(src))
		if(src:tmpmisc["swimming"]!=null&&!findtext(src:tmpmisc["swimming"],"shallow"))
			l+=2.1
	return ((round((layer-initial(layer)),6)/6)+1)
