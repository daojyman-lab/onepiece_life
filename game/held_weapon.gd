extends RefCounted

const Art=preload("res://pixel_assets.gd")
const ICONS={
	"무명 검":"Iron Sword","양업물 검":"Iron Sword","대업물 검":"Golden Sword",
	"최상대업물 검":"Golden Sword","귀향검":"Golden Sword","흑도":"Iron Sword",
	"수련용 외날검":"Iron Sword","손에 맞춘 발도검":"Iron Sword","잔불 곡도":"Iron Sword",
	"파수꾼의 대검":"Iron Sword","해독사의 단검":"Knife","결전의 전투도끼":"Axe",
	"눈금 새긴 길잡이봉":"Wooden Staff","목수장의 낡은 망치":"Hammer"
}
const WOOD=Color("#b66b43")
const STEEL=Color("#bed9eb")
const GOLD=Color("#ffcb54")
const DARK=Color("#19213a")

static func paint(c:Control,weapon:String,length:float) -> void:
	if weapon.is_empty() or length<=0: return
	if ICONS.has(weapon):
		var icon=Art.texture("icons/"+ICONS[weapon])
		if icon:
			var tint={"흑도":Color("#706091"),"잔불 곡도":Color("#ff9958")}.get(weapon,Color.WHITE)
			c.draw_texture_rect(icon,Rect2(-length/2,-length/2,length,length),false,tint)
			return
	# Segments on a 16 by 16 grid. Draw a shared dark silhouette beneath the highlights.
	var parts=[]
	match weapon:
		"낡은 권총","플린트록 쌍권총","장거리 저격총","사냥꾼의 장총":
			var dual=weapon=="플린트록 쌍권총"
			var rifle=weapon.ends_with("장총") or weapon.ends_with("저격총")
			for y in ([3,9] if dual else [7]):
				parts.append_array([[2,y+4,4,y,WOOD],[3,y+1,8,y+1,WOOD],[3,y,13 if rifle else 10,y,STEEL],[5,y-1,5,y,GOLD]])
			if weapon=="장거리 저격총": parts.append([6,5,10,5,DARK])
		"가죽 장갑","강철 너클","거인족의 건틀릿":
			var skin=WOOD if weapon=="가죽 장갑" else STEEL
			for x in range(4,12): parts.append([x,4+x%2,x,10,skin])
			parts.append_array([[3,7,5,10,skin],[4,11,11,11,GOLD],[5,12,10,12,WOOD]])
			if weapon=="거인족의 건틀릿": parts.append([4,6,11,6,GOLD])
		"장날의 나무 새총":
			parts=[[7,13,7,8,WOOD],[7,8,3,4,WOOD],[7,8,11,4,WOOD],[3,4,11,4,GOLD]]
		"해무 작살","요리사의 대형 포크":
			parts=[[7,13,7,6,WOOD],[5,6,9,6,STEEL],[5,3,5,6,STEEL],[9,3,9,6,STEEL],[7,2,7,6,STEEL]]
			if weapon=="해무 작살": parts.append([7,7,7,9,Color.CYAN])
		"이름난 강철창","스승이 다듬은 장창","수비대의 언월도":
			parts=[[2,13,11,4,WOOD],[9,6,13,2,STEEL],[9,5,10,6,GOLD]]
			if weapon=="수비대의 언월도": parts.append_array([[10,6,13,3,STEEL],[13,3,13,5,STEEL]])
		"흑산호 철퇴":
			parts=[[2,13,10,5,WOOD],[8,5,13,5,STEEL],[11,2,11,8,STEEL],[9,3,13,7,Color.MEDIUM_PURPLE]]
		_:
			for x in ([4,7,10] if weapon=="맞춤 손잡이 삼검" else ([5,10] if "쌍" in weapon else [7])):
				parts.append_array([[x,2,x,10,STEEL],[x,11,x,13,WOOD],[x-2,10,x+2,10,GOLD]])
	var unit=length/16.0
	for outline in [true,false]:
		var pad=1 if outline else 0
		for p in parts:
			var start=Vector2(p[0],p[1])
			var end=Vector2(p[2],p[3])
			var steps=maxi(absi(p[2]-p[0]),absi(p[3]-p[1]))
			for i in range(steps+1):
				var point=start.lerp(end,float(i)/maxi(1,steps)).round()
				c.draw_rect(Rect2((point-Vector2.ONE*(8+pad))*unit,Vector2.ONE*unit*(1+2*pad)),DARK if outline else p[4])
