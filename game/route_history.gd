extends RefCounted

static func visited(trip,road:Array,current:int) -> Dictionary:
	var lanes={}
	if current<=0 or road.is_empty(): return lanes
	if not (trip is Dictionary or (trip is Object and is_instance_valid(trip))): return lanes
	if not ("chapter" in trip and "boons" in trip): return lanes
	if not trip.chapter is int or trip.chapter not in range(1,6): return lanes
	if not trip.boons is Dictionary: return lanes
	var log_rows=trip.boons.get("route_log")
	if not log_rows is Array: return lanes
	for row in log_rows:
		if not row is Array or row.size()!=3: continue
		if not row[0] is int or row[0]!=trip.chapter: continue
		var step=row[1]
		if not step is int or step<0 or step>=current or step>=road.size(): continue
		if not road[step] is Array or not row[2] is String or row[2].is_empty(): continue
		var lane=road[step].find(row[2])
		if lane>=0: lanes[step]=lane
	return lanes
