proc
	BubbleSort(list/L)
		if(!L) return L
		for(var/ii=L.len;ii>1;ii--)
			var/now=L[ii]
			if(now)
				var/jj=ii-1
				var/next=L[jj]
				if(next&&now>next)
					do
						L.Swap(L.Find(now),jj)
						jj--
						if(jj>0)
							next=L[jj]
					while(next&&jj>0&&now>next)
		return L
	BubbleSort2(list/L)
		if(!L) return L
		for(var/ii=L.len;ii>1;ii--)
			var/now=L[ii]
			if(now)
				var/jj=ii-1
				var/next=L[jj]
				if(next&&L[now]>L[next])
					do
						L.Swap(L.Find(now),jj)
						jj--
						if(jj>0)
							next=L[jj]
					while(next&&jj>0&&L[now]>L[next])
		return L


