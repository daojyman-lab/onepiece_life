extends SceneTree
const Detail=preload("res://archive_detail.gd")

func _initialize():
	var e={
		"notes":["항구에서 자랐다"],"route":[[2,0,"전투"],[2,11,"보스"]],
		"journal":[{"title":"재회","action":"따라간다","benefit":"보상"}],
		"history":["기억".repeat(60),"약속"],"roles":[-1,0,-1,2],
		"decks":[["베기","베기"],["돌풍"],["물통"],["처방"]],
		"reserve":[["강타"],[],[],[]],"items":{"gear":["무명 검","","",""],"bag":["강철 너클"]},
		"fruits":{3:"mist"},"fruit_paths":{3:"guard"},"haki":{0:["패왕색"]},"relics":["교대 종"],
		"victories":[[1,"해적",4,true]],"turns":4,"bosses":1,"foe":["항구 경비대"],"win":false
	}
	var before=var_to_bytes(e)
	var expected=[["항구에서 자랐다","1 전투","12 보스","따라간다","약속"],
		["선장","항해사","공용","선의","베기 ×2","물통","강타","무명 검","강철 너클","해무 열매 (방어)","패왕색","교대 종"],
		["전투 1승","보스 해적 · 4턴 승리","마지막 패배   항구 경비대"]]
	for tab in range(3):
		var rows=Detail.lines(e,tab)
		for row in rows: assert(row.length()<=50 and not row.is_empty())
		for term in expected[tab]: assert(term in "\n".join(rows),term)
		assert(Detail.lines({},tab)==["기록이 없습니다."])
	assert(before==var_to_bytes(e))
	e.win=true
	e.trial=[0,true,7]
	assert("7턴 승리" in Detail.lines(e,2).back())
	print("PASS archive chronology, crew, decks, battle results, legacy and line lengths")
	quit()
