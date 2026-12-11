class_name FloorGen
## Náhodné patro jako v The Binding of Isaac: místnosti v mřížce propojené dveřmi.
## Na konci slepých chodeb leží boss, pokladová místnost a obchod.
## Patra jdou donekonečna: čím hlouběji, tím víc místností a nepřátel.
## Výsledek je jen „data“ (slovník); místnosti z nich staví room.gd.

const DIRS := [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
const LIMIT := 3                    # mřížka -3..3 (7 × 7 polí), aby se vešla do minimapy
const TILE := 16
const CELL_TILES := Vector2i(17, 11)   # jedno políčko mřížky = místnost 17 × 11 dlaždic (i se zdmi)
const BIG_CHANCE := 0.4                 # šance, že nová běžná místnost bude velká
const BIG_SHAPES := [Vector2i(2, 1), Vector2i(1, 2), Vector2i(2, 2)]
# dlaždice hned za dveřmi (v malé místnosti); u velké se posunou o políčko
const DOOR_ENTRY := {
	Vector2i.UP: Vector2i(8, 1), Vector2i.DOWN: Vector2i(8, 9),
	Vector2i.LEFT: Vector2i(1, 5), Vector2i.RIGHT: Vector2i(15, 5),
}

# rozestavení beden (souřadnice dlaždic uvnitř malé místnosti 1..15 × 1..9;
# velká místnost dostane jedno rozestavení pro každé své políčko)
const CRATE_SETS := [
	[],
	[Vector2i(4, 3), Vector2i(12, 3), Vector2i(4, 7), Vector2i(12, 7)],
	[Vector2i(7, 5), Vector2i(9, 5)],
	[Vector2i(5, 4), Vector2i(5, 6), Vector2i(11, 4), Vector2i(11, 6)],
	[Vector2i(3, 2), Vector2i(13, 2), Vector2i(3, 8), Vector2i(13, 8), Vector2i(8, 5)],
	[Vector2i(6, 3), Vector2i(10, 3), Vector2i(6, 7), Vector2i(10, 7)],
]


## Název patra pro HUD, např. „PATRO 2 · LAKOVNA“.
static func title(level: int) -> String:
	return Lang.t("PATRO %d · %s") % [level, Lang.t(FloorTheme.of(level)["name"])]


## level = číslo patra (1, 2, 3 …), owned = předměty, které robot už má
## (aby se mu přednostně nabízely nové).
##
## Velké místnosti (jako v Isaacovi): místnost může zabrat 1 políčko mřížky, 2 vedle sebe,
## 2 pod sebou nebo 2 × 2. Výsledek je slovník políčko → místnost; všechna políčka velké
## místnosti ukazují na TENTÝŽ slovník, takže stačí najít kterékoli její políčko.
static func generate(rng: RandomNumberGenerator, level := 1, owned: Array = []) -> Dictionary:
	var room_count := mini(9 + level, 15)     # 1. patro 10 místností, pak o jednu víc, nejvýš 15
	for attempt in 400:
		var rooms := {}
		var list: Array[Dictionary] = []
		_put(rooms, list, _new_room("start", Vector2i.ZERO, Vector2i.ONE))
		var guard := 0
		while list.size() < room_count and guard < 3000:
			guard += 1
			var from: Dictionary = list[rng.randi_range(0, list.size() - 1)]
			var cell: Vector2i = from["cells"][rng.randi_range(0, from["cells"].size() - 1)]
			var target: Vector2i = cell + DIRS[rng.randi_range(0, 3)]
			var size := Vector2i.ONE
			if list.size() > 1 and rng.randf() < BIG_CHANCE:
				size = BIG_SHAPES[rng.randi_range(0, BIG_SHAPES.size() - 1)]
			# kterým svým políčkem se nová místnost dotkne té staré
			var origin := target - Vector2i(rng.randi_range(0, size.x - 1), rng.randi_range(0, size.y - 1))
			if _fits(rooms, origin, size, from):
				_put(rooms, list, _new_room("normal", origin, size))
		if list.size() < room_count:
			continue

		_link(rooms, list)
		var dist := _distances(list)
		var dead_ends: Array[Dictionary] = []
		for room in list:
			if room["type"] != "start" and room["links"].size() == 1:
				dead_ends.append(room)
		if dead_ends.size() < 3:
			continue
		dead_ends.sort_custom(func(a, b): return dist[a["id"]] > dist[b["id"]])
		var boss: Dictionary = dead_ends[0]
		if dist[boss["id"]] < 3:                      # boss nesmí být hned vedle startu
			continue
		if boss["size"] == Vector2i.ONE and not _grow(rooms, boss, rng, attempt > 300):
			continue                                   # boss je vždy ve velké místnosti
		var small := dead_ends.slice(1).filter(func(r): return r["size"] == Vector2i.ONE)
		if small.size() < 2:                           # poklad a obchod jsou malé místnosti
			continue

		boss["type"] = "boss"
		boss["cleared"] = false
		small[0]["type"] = "treasure"
		small[0]["cleared"] = true      # bez nepřátel: nic se tu nečistí ani nepadá
		small[1]["type"] = "shop"
		small[1]["cleared"] = true
		for room in list:
			room["depth"] = dist[room["id"]]
			room["level"] = level
			var doors: Array[Dictionary] = []
			for c in room["cells"]:
				for d in DIRS:
					if rooms.has(c + d) and not is_same(rooms[c + d], room):
						doors.append({"cell": c, "dir": d, "boss": false})
			room["doors"] = doors
		for room in list:
			# dveře, které vedou do místnosti s bossem (nebo z ní), vypadají jinak
			for door in room["doors"]:
				door["boss"] = room["type"] == "boss" or rooms[door["cell"] + door["dir"]]["type"] == "boss"
			if room["type"] == "normal":
				_fill_normal(room, rng)
			_add_decor(room, rng)
		_place_items(small[0], small[1], boss, rng, owned)
		return {"rooms": rooms}
	push_error("FloorGen: patro se nepodařilo vytvořit")
	return {}


static func _new_room(type: String, origin: Vector2i, size: Vector2i) -> Dictionary:
	var cells: Array[Vector2i] = []
	for x in size.x:
		for y in size.y:
			cells.append(origin + Vector2i(x, y))
	return {
		"type": type,
		"origin": origin,     # levé horní políčko v mřížce patra
		"size": size,         # kolik políček zabírá (1×1, 2×1, 1×2, 2×2)
		"cells": cells,
		"cleared": type != "normal",
		"visited": false,
		"enemies": [],        # [{"kind", "pos"}]
		"crates": [],         # [Vector2]
		"pickups": [],        # [{"kind", "pos", "price"}]
		"items": [],          # [{"id", "pos", "price"}]
		"hatch": false,
	}


static func _put(rooms: Dictionary, list: Array[Dictionary], room: Dictionary) -> void:
	room["id"] = list.size()
	list.append(room)
	for c in room["cells"]:
		rooms[c] = room


## Vejde se sem nová místnost? Všechna její políčka musí být volná a v mřížce
## a smí sousedit jen s jedinou místností (`from`) – patro tak nemá kruhy ani shluky.
static func _fits(rooms: Dictionary, origin: Vector2i, size: Vector2i, from: Dictionary) -> bool:
	var inside := Rect2i(origin, size)
	for x in size.x:
		for y in size.y:
			var c := origin + Vector2i(x, y)
			if rooms.has(c) or absi(c.x) > LIMIT or absi(c.y) > LIMIT:
				return false
			for d in DIRS:
				var n: Vector2i = c + d
				if not inside.has_point(n) and rooms.has(n) and not is_same(rooms[n], from):
					return false
	return true


## Zvětší malou místnost na 2 × 1 (nebo 1 × 2) do volného místa, kde nikoho nepotká.
## Na výšku jen v nouzi (allow_tall): ve vysoké místnosti by boss začínal mimo obrazovku.
static func _grow(rooms: Dictionary, room: Dictionary, rng: RandomNumberGenerator, allow_tall := false) -> bool:
	var cell: Vector2i = room["origin"]
	var sides := [Vector2i.LEFT, Vector2i.RIGHT]
	if rng.randf() < 0.5:
		sides.reverse()
	for d in sides + ([Vector2i.UP, Vector2i.DOWN] if allow_tall else []):
		var extra: Vector2i = cell + d
		if rooms.has(extra) or absi(extra.x) > LIMIT or absi(extra.y) > LIMIT:
			continue
		var alone := true
		for d2 in DIRS:
			if extra + d2 != cell and rooms.has(extra + d2):
				alone = false
		if not alone:
			continue
		room["origin"] = Vector2i(mini(cell.x, extra.x), mini(cell.y, extra.y))
		room["size"] = Vector2i(2, 1) if d.y == 0 else Vector2i(1, 2)
		room["cells"] = [cell, extra] as Array[Vector2i]
		rooms[extra] = room
		return true
	return false


## Ke každé místnosti zapíše čísla sousedních místností ("links").
static func _link(rooms: Dictionary, list: Array[Dictionary]) -> void:
	for room in list:
		var links: Array[int] = []
		for c in room["cells"]:
			for d in DIRS:
				if rooms.has(c + d):
					var other: Dictionary = rooms[c + d]
					if not is_same(other, room) and not other["id"] in links:
						links.append(other["id"])
		room["links"] = links


static func tile_to_pos(t: Vector2i) -> Vector2:
	return Vector2(t.x * TILE + TILE / 2.0, t.y * TILE + TILE / 2.0)


## Velikost místnosti v dlaždicích včetně zdí (malá 17 × 11, velká 34 × 11 …).
static func tiles(room: Dictionary) -> Vector2i:
	return CELL_TILES * room["size"]


## O kolik pixelů je dané políčko velké místnosti posunuté od jejího levého horního rohu.
static func cell_offset(room: Dictionary, cell: Vector2i) -> Vector2:
	return Vector2((cell - room["origin"]) * CELL_TILES * TILE)


## Kolik dveří je každá místnost daleko od startu (prohledávání do šířky).
static func _distances(list: Array[Dictionary]) -> Dictionary:
	var dist := {0: 0}
	var queue: Array[int] = [0]
	while not queue.is_empty():
		var id: int = queue.pop_front()
		for n in list[id]["links"]:
			if not dist.has(n):
				dist[n] = dist[id] + 1
				queue.append(n)
	return dist


## Běžná místnost: bedny a nepřátelé. Čím dál od startu, tím víc nepřátel.
static func _fill_normal(room: Dictionary, rng: RandomNumberGenerator) -> void:
	var crate_tiles: Array[Vector2i] = []
	for c in room["cells"]:
		var shift: Vector2i = (c - room["origin"]) * CELL_TILES
		for t in CRATE_SETS[rng.randi_range(0, CRATE_SETS.size() - 1)]:
			crate_tiles.append(t + shift)
	var crates: Array[Vector2] = []
	for t in crate_tiles:
		crates.append(tile_to_pos(t))
	room["crates"] = crates

	var entries: Array[Vector2i] = []
	for door in room["doors"]:
		entries.append(DOOR_ENTRY[door["dir"]] + (door["cell"] - room["origin"]) * CELL_TILES)
	var size := tiles(room)
	var free: Array[Vector2i] = []
	for x in range(2, size.x - 2):
		for y in range(2, size.y - 2):
			var t := Vector2i(x, y)
			if t in crate_tiles:
				continue
			var near_door := false
			for e in entries:
				if absi(e.x - x) + absi(e.y - y) <= 4:
					near_door = true
			if not near_door:
				free.append(t)

	var extra := int((room["level"] - 1) / 2.0)   # každé druhé patro o nepřítele víc (nejvýš 8)
	var count := clampi(1 + room["depth"] + rng.randi_range(0, 1) + extra, 2, mini(5 + extra, 8))
	count = roundi(count * (1.0 + 0.5 * (room["cells"].size() - 1)))   # velká místnost = víc nepřátel
	var enemies: Array = []
	for i in count:
		if free.is_empty():
			break
		var t: Vector2i = free.pop_at(rng.randi_range(0, free.size() - 1))
		enemies.append({
			"kind": FloorTheme.pick_enemy(room["level"], rng),
			"pos": tile_to_pos(t),
			"elite": rng.randf() < FloorTheme.elite_chance(room["level"]),
		})
	room["enemies"] = enemies


## Ozdoby na podlaze: 3–6 náhodných obrázků z obrázku ozdob patra (mimo bedny a střed).
static func _add_decor(room: Dictionary, rng: RandomNumberGenerator) -> void:
	var decor := []
	var size := tiles(room)
	for i in rng.randi_range(3, 6) * room["cells"].size():
		var t := Vector2i(rng.randi_range(1, size.x - 2), rng.randi_range(1, size.y - 2))
		var pos := tile_to_pos(t)
		if t == size / 2 or pos in room["crates"]:
			continue
		decor.append({"frame": rng.randi_range(0, 3), "pos": pos, "flip": rng.randf() < 0.5})
	room["decor"] = decor


## Poklad: 2 předměty zdarma, ale robot si smí vzít jen jeden („choice“).
## Obchod: 3 předměty, článek baterie a EMP nálož za šrouby.
## Boss: po poražení nechá 1 předmět zdarma („boss_item“).
static func _place_items(treasure: Dictionary, shop: Dictionary, boss: Dictionary,
		rng: RandomNumberGenerator, owned: Array) -> void:
	var pool := Items.pick(6, owned, rng)
	var markup := mini(2 * (shop["level"] - 1), 10)   # předměty v obchodě dráž o 2 šrouby za patro
	treasure["items"] = [
		{"id": pool[0], "pos": tile_to_pos(Vector2i(6, 5)), "price": 0, "choice": true},
		{"id": pool[1], "pos": tile_to_pos(Vector2i(10, 5)), "price": 0, "choice": true},
	]
	shop["items"] = [
		{"id": pool[2], "pos": tile_to_pos(Vector2i(5, 4)), "price": rng.randi_range(6, 11) + markup},
		{"id": pool[3], "pos": tile_to_pos(Vector2i(8, 4)), "price": rng.randi_range(6, 11) + markup},
		{"id": pool[4], "pos": tile_to_pos(Vector2i(11, 4)), "price": rng.randi_range(6, 11) + markup},
	]
	shop["pickups"] = [
		{"kind": "battery", "pos": tile_to_pos(Vector2i(6, 7)), "price": 3},
		{"kind": "emp", "pos": tile_to_pos(Vector2i(10, 7)), "price": 4},
	]
	boss["boss_item"] = pool[5]
