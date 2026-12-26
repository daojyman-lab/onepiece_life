extends Control

var progress:float=0.0:
	set(value):
		progress=clampf(value,0.0,1.0)
		queue_redraw()

var kind:String="hit":
	set(value):
		kind=value
		queue_redraw()

func _init():
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	focus_mode=Control.FOCUS_NONE
	size=Vector2(128,128)

func _draw():
	if progress>=1.0: return
	var fade=1.0-smoothstep(0.28,1.0,progress)
	var travel=1.0-pow(1.0-progress,3.0)
	draw_set_transform(size*0.5,0.0,Vector2.ONE*minf(size.x,size.y)/128.0)
	match kind:
		"block": _block(fade,travel)
		"heal": _heal(fade,travel)
		_: _hit(fade,travel)

func _glint(center:Vector2,r:float,color:Color):
	var points=PackedVector2Array()
	for i in range(8):
		var ray=Vector2.RIGHT.rotated(i*PI/4.0)
		points.append(center+ray*Vector2(0.72,1.0)*r*(0.26 if i%2 else 1.0))
	draw_colored_polygon(points,color)

func _hit(fade:float,travel:float):
	var gold=Color("ffad34")
	gold.a=fade
	var white=Color(1.0,0.98,0.78,fade)
	draw_circle(Vector2.ZERO,23.0*(1.0-progress),Color(gold,0.36*fade))
	for i in range(11):
		var ray=Vector2.RIGHT.rotated(i*TAU/11.0+0.16)
		var side=ray.orthogonal()*(2.3-progress)
		var base=ray*(5.0+travel*(23.0+float(i%3)*5.0))
		var tip=base+ray*(15.0-8.0*progress+float(i%4)*3.0)
		draw_colored_polygon(PackedVector2Array([base-side,tip,base+side]),gold if i%2 else white)
	var dir=Vector2(0.82,-0.57)
	var edge=dir.orthogonal()
	var tail=dir*(-48.0+85.0*progress)
	var head=dir*(19.0+46.0*travel)
	var middle=tail.lerp(head,0.58)
	var width=8.0*(1.0-progress)
	draw_colored_polygon(PackedVector2Array([tail,middle+edge*width,head,middle-edge*width]),gold)
	draw_line(tail.lerp(head,0.14),head,white,3.6-3.0*progress,true)

func _block(fade:float,travel:float):
	var blue=Color(0.22,0.69,1.0,fade)
	var ice=Color(0.79,0.97,1.0,fade)
	var shield=PackedVector2Array()
	for p in [Vector2(0,-38),Vector2(32,-25),Vector2(28,9),Vector2(19,25),Vector2(0,39),Vector2(-19,25),Vector2(-28,9),Vector2(-32,-25)]:
		shield.append(p*(0.7+0.32*travel))
	draw_colored_polygon(shield,Color(0.08,0.47,0.88,fade*0.48))
	shield.append(shield[0])
	draw_polyline(shield,blue,6.0,true)
	draw_polyline(shield,ice,2.0,true)
	draw_line(shield[0]*0.76,shield[4]*0.76,ice,2.0,true)
	for angle in [0.0,PI]:
		draw_arc(Vector2.ZERO,36.0+travel*23.0,angle-0.64,angle+0.64,20,blue,3.0-progress*2.0,true)
	_glint(shield[1],10.0,ice)

func _heal(fade:float,travel:float):
	var green=Color(0.25,1.0,0.57,fade)
	var mint=Color(0.84,1.0,0.77,fade)
	draw_circle(Vector2(0,12-21*travel),30.0,Color(green,0.14*fade))
	for i in range(7):
		var x=float((i*37)%83)-41.0
		var y=14.0+float((i*19)%29)-travel*(42.0+float(i%3)*9.0)
		var radius=5.0+float(i%3)*2.0+2.0*sin(progress*TAU+i)
		_glint(Vector2(x,y),radius,mint if i%2 else green)
	var center=Vector2(0,13-27*travel)
	_glint(center,21.0,green)
	_glint(center,12.0,mint)
