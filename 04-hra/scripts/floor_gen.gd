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

# Rozložení místností (vnitřek malé místnosti 15 × 9 dlaždic, bez zdí).
# . podlaha   # pevná zeď (zastaví robota, nepřátele i střely)
# o jáma (robot ani pozemní nepřátelé ji nepřejdou, střely a drony přeletí)
# x bedna (dá se rozstřílet)
# Velká místnost dostane jedno rozložení pro každé své políčko. Rozložení, které by
# zatarasilo dveře, se zahodí a vylosuje se jiné (viz _layout_ok).
const LAYOUTS := [
	[   # prázdná
		"...............", "...............", "...............", "...............", "...............",
		"...............", "...............", "...............", "...............",
	],
	[   # 4 bedny v rozích
		"...............", "...............", "...x.......x...", "...............", "...............",
		"...............", "...x.......x...", "...............", "...............",
	],
	[   # bedny uprostřed
		"...............", "...............", "...............", "....x.....x....", "......x.x......",
		"....x.....x....", "...............", "...............", "...............",
	],
	[   # 4 sloupy
		"...............", "...............", "...##.....##...", "...##.....##...", "...............",
		"...##.....##...", "...##.....##...", "...............", "...............",
	],
	[   # jáma uprostřed
		"...............", "...............", "...............", "....ooooooo....", "....ooooooo....",
		"....ooooooo....", "...............", "...............", "...............",
	],
	[   # příkop napříč s mostem uprostřed
		"...............", "...............", "oooooo...oooooo", "...............", "...............",
		"...............", "...............", "...............", "...............",
	],
	[   # svislé příkopy
		"...o.......o...", "...o.......o...", "...o.......o...", "...............", "...............",
		"...............", "...o.......o...", "...o.......o...", "...o.......o...",
	],
	[   # rohové zídky (kryt)
		"...............", ".###.......###.", ".#...........#.", "...............", "...............",
		"...............", ".#...........#.", ".###.......###.", "...............",
	],
	[   # ostrůvek v jámě (sem v kroku 3 přibude kořist)
		"...............", "...............", ".....ooooo.....", ".....o...o.....", ".....o...o.....",
		".....o...o.....", ".....ooooo.....", "...............", "...............",
	],
	[   # zídky ve dvou řadách
		"...............", "..####...####..", "...............", "...............", "......###......",
		"...............", "...............", "..####...####..", "...............",
	],
	[   # jámy v rozích
		"oo...........oo", "oo...........oo", "...............", "...............", "...............",
		"...............", "...............", "oo...........oo", "oo...........oo",
	],
	[   # velký blok uprostřed
		"...............", "...............", "...............", "......###......", ".....#####.....",
		"......###......", "...............", "...............", "...............",
	],
	[   # zídky s bednami
		"...............", "...............", "..##.x...x.##..", "..#.........#..", "...............",
		"..#.........#..", "..##.x...x.##..", "...............", "...............",
	],
	[   # jámy a zídky na střídačku
		"...............", "...............", "...oo.....##...", "...oo.....##...", "...............",
		"...##.....oo...", "...##.....oo...", "...............", "...............",
	],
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
		for room in list:                     # předmět na ostrůvku (jen pro raketové boty)
			if room.has("island_item"):
				room["items"].append({"id": Items.pick(1, owned, rng)[0], "pos": room["island_item"], "price": 0})
				room.erase("island_item")
		_add_secret(rooms, list, rng, level, owned)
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


## Tajná místnost: malá místnost přilepená k běžné místnosti, kde nikoho jiného nepotká.
## Dveře do ní vypadají zevnitř jako prasklá zeď („secret“) – otevře je až EMP (room.gd).
## Uvnitř je tajný předmět (Items.SECRET) a pár šroubů. Když není kam ji dát, patro ji nemá.
static func _add_secret(rooms: Dictionary, list: Array[Dictionary], rng: RandomNumberGenerator,
		level: int, owned: Array) -> void:
	var spots := []
	for room in list:
		if room["type"] != "normal":
			continue
		var reach := reachable(room)
		for c in room["cells"]:
			for d in DIRS:
				if not _fits(rooms, c + d, Vector2i.ONE, room):
					continue
				var entry: Vector2i = DOOR_ENTRY[d] + (c - room["origin"]) * CELL_TILES
				var free := reach.has(entry)
				for x in range(-1, 2):
					for y in range(-1, 2):
						var t := entry + Vector2i(x, y)
						if room["grid"].has(t) or tile_to_pos(t) in room["crates"]:
							free = false
				if free:
					spots.append([room, c, d])
	if spots.is_empty():
		return
	var spot: Array = spots[rng.randi_range(0, spots.size() - 1)]
	var parent: Dictionary = spot[0]
	var cell: Vector2i = spot[1]
	var dir: Vector2i = spot[2]
	var secret := _new_room("secret", cell + dir, Vector2i.ONE)
	_put(rooms, list, secret)
	secret["level"] = level
	secret["depth"] = parent["depth"] + 1
	secret["links"] = [parent["id"]]
	parent["links"].append(secret["id"])
	secret["doors"] = [{"cell": cell + dir, "dir": -dir, "boss": false}]
	parent["doors"].append({"cell": cell, "dir": dir, "boss": false, "secret": true})
	# hned za tajnými dveřmi nesmí stát sud, ocelová bedna ani nástraha
	var entry_pos := tile_to_pos(DOOR_ENTRY[dir] + (cell - parent["origin"]) * CELL_TILES)
	for key in ["barrels", "steel"]:
		parent[key] = parent[key].filter(func(p): return p.distance_to(entry_pos) > 24.0)
	parent["hazards"] = parent["hazards"].filter(func(h): return h["pos"].distance_to(entry_pos) > 24.0)
	var middle := Vector2i(8, 5)
	if FloorTheme.of(level)["name"] == "JÁDRO":
		# na patře Jádra čeká v tajné místnosti tajný boss PROTOTYP; předmět dostane robot až po něm
		secret["secret_boss"] = true
		secret["cleared"] = false
		secret["reward"] = Items.pick_secret(owned, rng)
		_grow(rooms, secret, rng)              # když je místo, bude místnost větší
		_add_decor(secret, rng)
		return
	secret["items"] = [{"id": Items.pick_secret(owned, rng), "pos": tile_to_pos(middle), "price": 0}]
	for off in [Vector2i(-3, 2), Vector2i(3, 2), Vector2i(0, 3)]:
		secret["pickups"].append({"kind": "screw", "pos": tile_to_pos(middle + off), "price": 0})
	_add_decor(secret, rng)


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
	var entries: Array[Vector2i] = []
	for door in room["doors"]:
		entries.append(DOOR_ENTRY[door["dir"]] + (door["cell"] - room["origin"]) * CELL_TILES)
	# vylosuje rozložení (pro každé políčko jedno) a zkusí jiné, když by zatarasilo dveře
	for attempt in 12:
		var grid := {}
		var crate_tiles: Array[Vector2i] = []
		for c in room["cells"]:
			var shift: Vector2i = (c - room["origin"]) * CELL_TILES + Vector2i.ONE
			var layout: Array = LAYOUTS[rng.randi_range(0, LAYOUTS.size() - 1)] if attempt < 11 else LAYOUTS[0]
			for y in layout.size():
				for x in layout[y].length():
					var ch: String = layout[y][x]
					if ch == "x":
						crate_tiles.append(Vector2i(x, y) + shift)
					elif ch != ".":
						grid[Vector2i(x, y) + shift] = ch
		room["grid"] = grid
		var crates: Array[Vector2] = []
		for t in crate_tiles:
			crates.append(tile_to_pos(t))
		room["crates"] = crates
		if _layout_ok(room, entries, crate_tiles):
			break

	var reach := reachable(room)
	_island_loot(room, reach, rng)
	var crate_at: Array = room["crates"].map(func(pos): return Vector2i(pos / TILE))
	var size := tiles(room)
	var free: Array[Vector2i] = []
	for x in range(2, size.x - 2):
		for y in range(2, size.y - 2):
			var t := Vector2i(x, y)
			if t in crate_at or not reach.has(t):     # ne v bedně, zdi, jámě ani na ostrůvku
				continue
			var near_door := false
			for e in entries:
				if absi(e.x - x) + absi(e.y - y) <= 4:
					near_door = true
			if not near_door:
				free.append(t)

	_add_hazards(room, free, rng)

	var extra := int((room["level"] - 1) / 2.0)   # každé druhé patro o nepřítele víc (nejvýš 8)
	var count := clampi(1 + room["depth"] + rng.randi_range(0, 1) + extra, 2, mini(5 + extra, 8))
	count = roundi(count * (1.0 + 0.5 * (room["cells"].size() - 1)))   # velká místnost = víc nepřátel
	var enemies: Array = []
	for i in count:
		if free.is_empty():
			break
		var t: Vector2i = free.pop_at(rng.randi_range(0, free.size() - 1))
		var elite := rng.randf() < FloorTheme.elite_chance(room["level"])
		enemies.append({
			"kind": FloorTheme.pick_enemy(room["level"], rng),
			"pos": tile_to_pos(t),
			"elite": elite,
			# šampion (jen když není elitní): zbarvený, s jednou zvláštností – viz enemy.gd
			"champion": Enemy.CHAMPIONS[rng.randi_range(0, 3)]
				if not elite and rng.randf() < FloorTheme.champion_chance(room["level"]) else "",
		})
	room["enemies"] = enemies


## Ostrůvek = podlaha, kam se pěšky nedojde (obehnaná jámou). Leží na něm kořist:
## šrouby, někdy článek baterie nebo EMP, vzácně předmět. Dostane se k ní jen robot
## s raketovými botami (nebo ji přitáhne magnet na šrouby).
static func _island_loot(room: Dictionary, reach: Dictionary, rng: RandomNumberGenerator) -> void:
	var size := tiles(room)
	var island: Array[Vector2i] = []
	for x in range(1, size.x - 1):
		for y in range(1, size.y - 1):
			var t := Vector2i(x, y)
			if not room["grid"].has(t) and not reach.has(t):
				island.append(t)
	if island.is_empty():
		return
	island.sort()
	var middle: Vector2i = island[island.size() / 2]
	if rng.randf() < 0.2:
		room["island_item"] = tile_to_pos(middle)
	else:
		room["pickups"].append({"kind": ["battery", "emp"][rng.randi_range(0, 1)] if rng.randf() < 0.5 else "screw",
			"pos": tile_to_pos(middle), "price": 0})
	for i in 2:
		var t: Vector2i = island[rng.randi_range(0, island.size() - 1)]
		if t != middle:
			room["pickups"].append({"kind": "screw", "pos": tile_to_pos(t) + Vector2(rng.randf_range(-3, 3), rng.randf_range(-3, 3)), "price": 0})


## Nástrahy: sudy, ocelové bedny (jen EMP) a věci na podlaze (hroty, olej, kyselina,
## zrychlovací plošina). Na každé políčko místnosti 0–2, v hlubších patrech víc.
## Berou si místa ze seznamu `free`, takže na nich pak nestojí nepřítel.
const HAZARD_WEIGHTS := {"barrel": 25, "steel": 15, "spikes": 20, "oil": 15, "acid": 10, "speed": 15}


static func _add_hazards(room: Dictionary, free: Array[Vector2i], rng: RandomNumberGenerator) -> void:
	room["steel"] = []
	room["barrels"] = []
	room["hazards"] = []
	var count := 0
	for c in room["cells"]:
		count += rng.randi_range(0, 2) + (1 if room["level"] >= 3 and rng.randf() < 0.5 else 0)
	for i in count:
		if free.size() < 6:
			return
		var t: Vector2i = free.pop_at(rng.randi_range(0, free.size() - 1))
		var kind := _weighted(HAZARD_WEIGHTS, rng)
		if kind == "acid" and room["level"] < 2:       # kyselina až od 2. patra
			kind = "oil"
		match kind:
			"barrel":
				room["barrels"].append(tile_to_pos(t))
			"steel":
				room["steel"].append(tile_to_pos(t))
			_:
				room["hazards"].append({"kind": kind, "pos": tile_to_pos(t)})


static func _weighted(weights: Dictionary, rng: RandomNumberGenerator) -> String:
	var total := 0
	for k in weights:
		total += weights[k]
	var roll := rng.randi_range(1, total)
	for k in weights:
		roll -= weights[k]
		if roll <= 0:
			return k
	return weights.keys()[0]


## Rozložení je v pořádku, když jsou všechny dveře propojené po zemi a hned u dveří
## (dlaždice za dveřmi a 8 okolo) není zeď, jáma ani bedna – robot musí mít kam vstoupit.
static func _layout_ok(room: Dictionary, entries: Array[Vector2i], crate_tiles: Array[Vector2i]) -> bool:
	for e in entries:
		for dx in range(-1, 2):
			for dy in range(-1, 2):
				var t: Vector2i = e + Vector2i(dx, dy)
				if room["grid"].has(t) or t in crate_tiles:
					return false
	var reach := reachable(room)
	for e in entries:
		if not reach.has(e):
			return false
	return true


## Dlaždice, kam se robot dostane pěšky od prvních dveří (bedny se dají rozstřílet,
## takže je počítá jako průchozí). Co tu není, je zeď, jáma, nebo ostrůvek za jámou.
static func reachable(room: Dictionary) -> Dictionary:
	var size := tiles(room)
	var grid: Dictionary = room.get("grid", {})
	var start: Vector2i = size / 2
	if not room.get("doors", []).is_empty():
		var door: Dictionary = room["doors"][0]
		start = DOOR_ENTRY[door["dir"]] + (door["cell"] - room["origin"]) * CELL_TILES
	var seen := {start: true}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var t: Vector2i = queue.pop_back()
		for d in DIRS:
			var n: Vector2i = t + d
			if n.x < 1 or n.y < 1 or n.x > size.x - 2 or n.y > size.y - 2:
				continue
			if seen.has(n) or grid.has(n):
				continue
			seen[n] = true
			queue.append(n)
	return seen


## Ozdoby na podlaze: 3–6 náhodných obrázků z obrázku ozdob patra (mimo bedny a střed).
static func _add_decor(room: Dictionary, rng: RandomNumberGenerator) -> void:
	var decor := []
	var size := tiles(room)
	for i in rng.randi_range(3, 6) * room["cells"].size():
		var t := Vector2i(rng.randi_range(1, size.x - 2), rng.randi_range(1, size.y - 2))
		var pos := tile_to_pos(t)
		if t == size / 2 or pos in room["crates"] or room.get("grid", {}).has(t):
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
