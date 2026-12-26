extends Control

const INK=Color("#101929")
const GOLD=Color("#efb449")
const DIM=Color("#34445a")
const SPENT=Color("#878e99")

var turn:int=1:
	set(value):
		turn=maxi(value,1)
		queue_redraw()

func _init():
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	custom_minimum_size=Vector2(180,24)

func _draw():
	var s=minf(size.x/180.0,size.y/24.0)
	if s<=0: return
	draw_set_transform(size*0.5-Vector2(90,12)*s,0,Vector2.ONE*s)
	for i in range(4):
		var x=22+i*45
		var current=turn==i+1
		var tint=SPENT if turn>4 else (GOLD if i+1<=turn else DIM)
		var light=Color("#fffbd4") if current else tint
		draw_rect(Rect2(x-21,1,42,22),INK)
		draw_rect(Rect2(x-21,1,42,22),light if current else tint.darkened(0.25),false,1)
		for side in [-1,1]:
			var edge=x+17*side
			draw_colored_polygon(PackedVector2Array([
				Vector2(x+4*side,9),Vector2(edge,5),
				Vector2(edge,14),Vector2(x+4*side,11)
			]),light if current else tint.darkened(0.22))
		if current:
			draw_circle(Vector2(x,10),9,Color(1,0.76,0.17,0.4),true,-1,true)
		draw_colored_polygon(PackedVector2Array([
			Vector2(x-5,7),Vector2(x,3),Vector2(x+5,7)
		]),tint)
		draw_rect(Rect2(x-3,8,6,4),light)
		draw_rect(Rect2(x-5,12,10,2),tint)
		draw_colored_polygon(PackedVector2Array([
			Vector2(x-3,14),Vector2(x+3,14),Vector2(x+5,21),Vector2(x-5,21)
		]),tint)
		draw_rect(Rect2(x-4,16,8,2),INK)
