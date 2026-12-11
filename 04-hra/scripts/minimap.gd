extends Control
## Minimapa patra v pravém horním rohu.
## Navštívené místnosti jsou světlé, sousední (viděné přes dveře) tmavé,
## aktuální tyrkysová. Ikonky: boss = červená lebka, poklad = žlutá truhla, obchod = zelený šroub.
## Kolem je rámeček, aby si mapy hráč všiml.

const CELL := Vector2(7, 4)
const GAP := 1.0
const LIMIT := 3

var rooms := {}
var current := Vector2i.ZERO


func update_map(the_rooms: Dictionary, current_pos: Vector2i) -> void:
	rooms = the_rooms
	current = current_pos
	queue_redraw()


func _draw() -> void:
	var frame := Rect2(Vector2(-3, -3), size + Vector2(6, 6))
	draw_rect(frame, Color(0.02, 0.03, 0.05, 0.7))
	draw_rect(frame, Color(0.42, 0.46, 0.52), false, 1.0)               # ocelový rámeček
	for c in [frame.position, Vector2(frame.end.x - 2, frame.position.y),
			Vector2(frame.position.x, frame.end.y - 2), frame.end - Vector2(2, 2)]:
		draw_rect(Rect2(c, Vector2(2, 2)), Color(0.1, 0.9, 0.82))      # tyrkysové rohy
	var here: Dictionary = rooms.get(current, {})
	var drawn := []                 # velká místnost má víc políček, nakreslí se jen jednou
	for pos in rooms:
		var r: Dictionary = rooms[pos]
		if r["id"] in drawn:
			continue
		drawn.append(r["id"])
		var known: bool = r["visited"] or r["cells"].any(_next_to_visited)
		if not known:
			continue
		var origin: Vector2i = r["origin"]
		var p := Vector2(origin.x + LIMIT, origin.y + LIMIT) * (CELL + Vector2(GAP, GAP))
		var box := Rect2(p, Vector2(r["size"]) * (CELL + Vector2(GAP, GAP)) - Vector2(GAP, GAP))
		var color := Color(0.22, 0.24, 0.3)
		if r["visited"]:
			color = Color(0.62, 0.66, 0.72)
		if is_same(r, here):
			color = Color(0.1, 0.9, 0.82)
		draw_rect(box, color)
		_draw_icon(r["type"], box.get_center())


## Ikonka 5 × 3 px uprostřed políčka (pixel po pixelu, aby byla ostrá).
const ICONS := {
	"boss": ["rrrrr", "rkrkr", ".rrr."],          # lebka
	"treasure": ["yyyyy", "ykkky", "yyyyy"],      # truhla
	"shop": [".ggg.", "ggkgg", ".ggg."],          # šroub
}
const ICON_COLORS := {"r": Color(0.95, 0.2, 0.25), "y": Color(1.0, 0.8, 0.2),
	"g": Color(0.35, 0.9, 0.45), "k": Color(0.05, 0.05, 0.08)}


func _draw_icon(type: String, center: Vector2) -> void:
	if not ICONS.has(type):
		return
	var rows: Array = ICONS[type]
	var origin := (center - Vector2(2.5, 1.5)).floor()
	for y in rows.size():
		for x in rows[y].length():
			var ch: String = rows[y][x]
			if ch != ".":
				draw_rect(Rect2(origin + Vector2(x, y), Vector2.ONE), ICON_COLORS[ch])


func _next_to_visited(pos: Vector2i) -> bool:
	for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		var n: Vector2i = pos + d
		if rooms.has(n) and rooms[n]["visited"] and not is_same(rooms[n], rooms[pos]):
			return true
	return false
