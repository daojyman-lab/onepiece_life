extends Control

const INK=Color("#10182b")
const BRASS=Color("#f7c268")
const STEEL=Color("#abc1ce")
const LIGHT=Color("#e5f6fa")
const COLORS=["#268d99","#ce653c","#607fbb","#a44366"]

var chapter=2:
	set(value):
		chapter=clampi(value,2,5)
		queue_redraw()
var ratio=1.0:
	set(value):
		ratio=clampf(value,0.0,1.0)
		queue_redraw()

func _init():
	mouse_filter=MOUSE_FILTER_IGNORE
	custom_minimum_size=Vector2(84,112)

func _plate(coords,fill,edge=2.0):
	var p=PackedVector2Array()
	for i in range(0,coords.size(),2):
		p.append(Vector2(coords[i],coords[i+1]))
	draw_colored_polygon(p,fill)
	if edge>0:
		p.append(p[0])
		draw_polyline(p,INK,edge,true)

func _line(x,y,u,v,color,w=2.0):
	draw_line(Vector2(x,y),Vector2(u,v),color,w,true)

func _draw():
	var factor=minf(size.x/84.0,size.y/112.0)
	draw_set_transform(Vector2(size.x/2-42*factor,size.y-112*factor),0,Vector2.ONE*factor)
	var coat=Color(COLORS[chapter-2])
	var dark=coat.darkened(0.45)
	var bright=coat.lightened(0.38)
	# Back flap, braced boots, and breastplate.
	_plate([53,49,69,57,80,93,64,88,57,93],dark)
	_plate([27,80,43,82,39,104,35,110,14,110,15,104,24,101],INK)
	_plate([45,83,61,80,68,102,66,110,45,110,46,105,53,101],INK)
	_line(52,97,64,94,BRASS,3)
	_line(47,107,55,104,STEEL)
	_line(17,107,26,104,STEEL)
	_plate([31,51,56,46,66,62,61,75,66,88,54,92,43,87,32,91,21,84],coat)
	_plate([37,57,51,54,59,64,56,76,40,79],STEEL)
	_plate([37,72,62,70,63,78,36,80],INK)
	_line(49,73,50,78,BRASS,5)
	# Distinct helmet fin silhouettes for each fleet.
	match chapter:
		2: _plate([38,26,46,16,61,15,53,20,57,22,47,28],coat)
		3: _plate([38,25,41,18,54,12,70,16,60,18,67,22,48,21,46,26],coat)
		4: _plate([34,24,35,13,42,20,50,12,50,21,62,16,55,29],bright)
		5: _plate([32,27,29,13,39,19,45,11,48,20,60,14,54,28],BRASS)
	_plate([21,36,30,26,43,23,55,26,63,36,64,53,55,57,32,55,23,48],STEEL)
	_plate([44,25,54,28,61,37,61,51,52,54,52,35],dark,0)
	_plate([23,39,50,38,45,51,29,53,23,48],INK)
	_line(26,42,32,44,BRASS,2.5)
	_line(35,44,41,41,BRASS,2.5)
	_plate([15,39,22,34,52,33,61,36,52,39],BRASS)
	_line(28,31,37,27,LIGHT)
	_plate([45,39,55,39,56,50,47,55,42,49],coat)
	draw_circle(Vector2(50,44),2,BRASS,true,-1,true)
	# Layered shoulder and gauntlet behind the shield.
	_plate([43,57,52,51,64,53,71,62,61,68,45,65],coat)
	_line(46,61,67,60,BRASS,2.5)
	_plate([44,64,61,67,56,76,37,74],STEEL)
	_line(52,66,49,74,INK)
	# Anchor embossed on a curved kite shield.
	_plate([6,56,28,49,43,55,44,74,38,87,23,99,11,91,5,73],BRASS,2.5)
	_plate([10,59,28,53,39,58,40,74,34,84,23,94,14,87,9,72],coat)
	_plate([28,54,38,59,39,74,33,83,24,92],dark,0)
	draw_circle(Vector2(24,64),3.5,LIGHT,false,2,true)
	_line(24,67,23,83,LIGHT,3)
	_line(17,70,31,70,LIGHT,2.5)
	_line(15,76,18,81,LIGHT,2.5)
	_line(18,81,23,84,LIGHT,2.5)
	_line(23,84,31,79,LIGHT,2.5)
	_line(31,79,33,74,LIGHT,2.5)
	# One segment per hit required to break the escort.
	draw_rect(Rect2(11,1,62,8),INK)
	var width=60.0/chapter
	for i in range(chapter):
		var slot=Rect2(13+width*i,3,width-2,4)
		draw_rect(slot,Color("#39435d"))
		var fill=clampf(chapter*ratio-i,0,1)
		if fill>0:
			slot.size.x*=fill
			draw_rect(slot,BRASS)
