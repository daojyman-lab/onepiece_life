extends SceneTree

const MapView=preload("res://route_map.gd")
const Lines=preload("res://route_lines.gd")
const EPS=0.001

func valid_path(a:Vector2,b:Vector2) -> bool:
	var points:PackedVector2Array=Lines.path(a,b)
	var reverse:PackedVector2Array=Lines.path(b,a)
	var n=points.size()
	if n<2 or reverse.size()!=n or points[0]!=a or points[-1]!=b: return false
	var mid=(a+b)*0.5
	var direction=(b-a).sign()
	var bends=[0,0]
	var span=0.0
	for i in range(n):
		var p=points[i]
		if not p.is_finite() or p.distance_to(reverse[n-1-i])>EPS: return false
		if (p+points[n-1-i]).distance_to(2*mid)>EPS: return false
		if i==0: continue
		var delta=p-points[i-1]
		if delta.length()<EPS or delta.x*direction.x< -EPS or delta.y*direction.y< -EPS: return false
		if a.x==b.x:
			if absf(p.x-a.x)>EPS: return false
			continue
		if i in [1,n-1] and absf(delta.x)>EPS: return false
		if absf(delta.y)<EPS:
			if absf(p.y-mid.y)>EPS: return false
			span+=absf(delta.x)
		elif absf(delta.x)>EPS:
			bends[0 if (p.y-mid.y)*direction.y<=EPS else 1]+=1
		if i>=2 and absf((points[i-1]-points[i-2]).angle_to(delta))>=PI/2: return false
	return a.x==b.x or (span>EPS and bends[0]>=2 and bends[1]>=2)

func _initialize():
	var view=MapView.new()
	var count=0
	# Include the clipped rows just beyond the viewport at both scroll positions.
	view.road=[[0],[0,1],[0,1,2],[0,1,2],[0,1],[0,1],[0],[0],[0,1,2],[0]]
	for size in [Vector2(480,430),Vector2(853,561),Vector2(1440,840)]:
		view.size=size
		for first in [0,3]:
			view.first=first
			for i in range(maxi(0,first-1),mini(first+view.ROWS,view.road.size()-1)):
				for j in range(view.road[i].size()):
					for k in range(view.road[i+1].size()):
						var a=view._point(i,j)
						var b=view._point(i+1,k)
						assert(valid_path(a,b),"Route geometry %s -> %s"%[a,b])
						count+=1
	view.free()
	print("PASS %d route lines, reversed endpoints, symmetry, rounded bends and center spans"%count)
	quit()
