extends Node2D
## Jedna místnost patra: podlaha, zdi, dveře, bedny, nepřátelé, věci a předměty.
## Postaví se z dat, která připravil floor_gen.gd. Když hráč odejde, místnost
## se smaže; co se v ní stalo (vyčištěno, sebrané věci), zůstává v datech.

signal door_entered(door: Dictionary)     # {"cell", "dir"} – kterými dveřmi robot odešel
signal cleared
signal hatch_entered

const TILE := 16
# dlaždice dveří v malé místnosti; ve velké se posunou o políčko (FloorGen.CELL_TILES)
const DOOR_TILES := {
	Vector2i.UP: Vector2i(8, 0),
	Vector2i.DOWN: Vector2i(8, 10),
	Vector2i.LEFT: Vector2i(0, 5),
	Vector2i.RIGHT: Vector2i(16, 5),
}
const DOOR_ROTATION := {
	Vector2i.UP: 0.0, Vector2i.DOWN: PI, Vector2i.LEFT: -PI / 2.0, Vector2i.RIGHT: PI / 2.0,
}

const T_DOOR_OPEN := preload("res://assets/sprites/door_open.png")
const T_DOOR_CLOSED := preload("res://assets/sprites/door_closed.png")
const T_BOSS_OPEN := preload("res://assets/sprites/door_boss_open.png")
const T_BOSS_CLOSED := preload("res://assets/sprites/door_boss_closed.png")
const T_BOSS_FRAME := preload("res://assets/sprites/door_boss_frame.png")
const T_CRACK := preload("res://assets/sprites/wall_crack.png")   # tajné dveře: prasklina přes zeď
const T_HATCH := preload("res://assets/sprites/hatch.png")
const T_PIT := preload("res://assets/sprites/pit.png")
const PIT_LAYER := 64          # fyzikální vrstva 7: jámy (zastaví robota a pozemní nepřátele, ne střely)

const ENEMIES := {
	"drone": preload("res://scripts/enemies/drone.gd"),
	"cart": preload("res://scripts/enemies/cart.gd"),
	"turret": preload("res://scripts/enemies/turret.gd"),
	"sprayer": preload("res://scripts/enemies/sprayer.gd"),
	"bomber": preload("res://scripts/enemies/bomber.gd"),
	"blob": preload("res://scripts/enemies/blob.gd"),
	"ladle": preload("res://scripts/enemies/ladle.gd"),
	"shield": preload("res://scripts/enemies/shield_drone.gd"),
	"spark": preload("res://scripts/enemies/spark.gd"),
	# --- verze 0.9 ---
	"endo": preload("res://scripts/enemies/endo.gd"),
	"crab": preload("res://scripts/enemies/crab.gd"),
	"magnet": preload("res://scripts/enemies/magnet_drone.gd"),
	"welder": preload("res://scripts/enemies/welder.gd"),
}
const SECRET_BOSS := preload("res://scripts/enemies/boss_proto.gd")
const PICKUP := preload("res://scripts/pickup.gd")
const PEDESTAL := preload("res://scripts/item_pedestal.gd")
const CRATE := preload("res://scripts/crate.gd")
const BARREL := preload("res://scripts/barrel.gd")
const HAZARD := preload("res://scripts/hazard.gd")
const RARE_ITEM_ROOM := 0.02     # šance na předmět za vyčištění místnosti
const RARE_ITEM_CRATE := 0.015   # šance na předmět z rozbité bedny

var data: Dictionary
var w := 17                    # šířka v dlaždicích včetně zdí (velká místnost 34)
var h := 11                    # výška v dlaždicích včetně zdí (velká místnost 22)
var size_px := Vector2(272, 176)
var inside := Rect2(16, 16, 240, 144)    # vnitřek bez zdí (v pixelech)
var center := Vector2(136, 88)
var _hatch: Area2D             # poklop do dalšího patra (po poražení bosse)
var theme: Dictionary      # vzhled patra (floor_theme.gd)
var player: Node2D
var game: Node
var boss: Node2D
var doors_open := true
var _door_sprites := {}
var _door_blockers := {}
var _cracks := {}                # tajné dveře, které ještě nikdo neodhalil → sprite praskliny
var _alive := 0
var grid := {}                 # vnitřní zdi a jámy: dlaždice → "#" nebo "o" (z floor_gen.gd)
var reach := {}                # dlaždice, kam se dá dojít pěšky (ostrůvky za jámou sem nepatří)
var _nav_ground: AStarGrid2D   # hledání cesty pro pozemní nepřátele (obchází zdi, jámy, bedny)
var _nav_air: AStarGrid2D      # pro létající (přeletí jámy, zdi a bedny musí obletět)


func build(room_data: Dictionary, the_player: Node2D, the_game: Node) -> void:
	data = room_data
	player = the_player
	game = the_game
	theme = FloorTheme.of(data["level"])
	var t := FloorGen.tiles(data)
	w = t.x
	h = t.y
	size_px = Vector2(w, h) * TILE
	inside = Rect2(TILE, TILE, (w - 2) * TILE, (h - 2) * TILE)
	center = size_px / 2.0
	grid = data.get("grid", {})
	reach = FloorGen.reachable(data)
	y_sort_enabled = true
	_build_floor()
	_build_walls()
	_build_decor()
	_build_ambient()
	for pos in data["crates"]:
		_add_crate(pos)
	for pos in data.get("steel", []):
		_add_crate(pos, true)
	for pos in data.get("barrels", []):
		var b := BARREL.new()
		b.setup(pos, self)
		add_child(b)
	for hz in data.get("hazards", []):
		add_child(HAZARD.new().setup(hz))
	_build_nav()
	for p in data["pickups"]:
		_add_pickup(p)
	for item in data["items"]:
		_add_pedestal(item)
	if data["hatch"]:
		_add_hatch()
	_set_doors(data["cleared"], false)


## Zavolá se, když už robot v místnosti stojí: teprve teď se objeví nepřátelé.
func start() -> void:
	if data["cleared"]:
		return
	if data.get("secret_boss", false):          # tajný boss v tajné místnosti (patro Jádra)
		boss = SECRET_BOSS.new()
		boss.position = center + Vector2(0, -24)
		boss.level = data["level"]
		boss.setup(self, player)
		boss.died.connect(_on_secret_boss_died)
		add_child(boss)
		_alive = 1
		if game and game.has_method("on_boss_appeared"):
			game.on_boss_appeared(boss)
		return
	if data["type"] == "boss":
		boss = theme["boss"].new()
		boss.position = Vector2(center.x, maxf(inside.position.y + 44.0, center.y - 50.0))   # ve vysoké místnosti blíž středu
		boss.level = data["level"]
		boss.setup(self, player)
		boss.died.connect(_on_boss_died)
		add_child(boss)
		_alive = 1
		Stats.reached_boss = true
		if game and game.has_method("on_boss_appeared"):
			game.on_boss_appeared(boss)
		return
	for e in data["enemies"]:
		add_enemy(e["kind"], e["pos"], {"elite": e.get("elite", false), "champion": e.get("champion", "")}, false)
	if _alive == 0:
		_on_cleared()


## Přidá nepřítele do místnosti. opts = vlastnosti, které se mu nastaví před startem
## (např. {"small": true} pro malou Taveninu). Používají to i bossové pro pomocníky
## a Tavenina, když se rozpadne. deferred: přidat až po fyzice (volá se z ní).
func add_enemy(kind: String, pos: Vector2, opts := {}, deferred := true) -> Node2D:
	var enemy: Node2D = ENEMIES[kind].new()
	enemy.kind = kind
	enemy.position = _free_spot(pos)
	enemy.level = data["level"]
	for key in opts:
		enemy.set(key, opts[key])
	enemy.setup(self, player)
	enemy.died.connect(_on_enemy_died)
	_alive += 1
	if deferred:
		add_child.call_deferred(enemy)
	else:
		add_child(enemy)
	return enemy


func shake(amount: float) -> void:
	if game and game.has_method("shake"):
		game.shake(amount)


# ---------- stavba ----------

func _build_floor() -> void:
	var floor_sprite := Sprite2D.new()
	floor_sprite.texture = theme["floor"]
	floor_sprite.centered = false
	floor_sprite.region_enabled = true
	floor_sprite.region_rect = Rect2(0, 0, (w - 2) * TILE, (h - 2) * TILE)
	floor_sprite.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	floor_sprite.position = Vector2(TILE, TILE)
	floor_sprite.z_index = -10
	add_child(floor_sprite)


func _build_walls() -> void:
	var walls := StaticBody2D.new()
	walls.collision_layer = 1
	walls.collision_mask = 0
	add_child(walls)
	var door_tiles := {}                 # dlaždice → číslo dveří
	for i in data["doors"].size():
		var door: Dictionary = data["doors"][i]
		door_tiles[DOOR_TILES[door["dir"]] + (door["cell"] - data["origin"]) * FloorGen.CELL_TILES] = i
	for x in w:
		for y in h:
			if x != 0 and y != 0 and x != w - 1 and y != h - 1:
				continue
			var t := Vector2i(x, y)
			var tile_pos := Vector2(x * TILE + TILE / 2.0, y * TILE + TILE / 2.0)
			if door_tiles.has(t):
				_build_door(door_tiles[t], tile_pos)
				continue
			var s := Sprite2D.new()
			s.texture = theme["wall"]
			s.position = tile_pos
			s.z_index = -5
			add_child(s)
			var shape := CollisionShape2D.new()
			var r := RectangleShape2D.new()
			r.size = Vector2(TILE, TILE)
			shape.shape = r
			shape.position = tile_pos
			walls.add_child(shape)
	_build_inner(walls)


## Vnitřní zdi (stejné jako obvodové) a jámy (vlastní vrstva, střely je přeletí).
func _build_inner(walls: StaticBody2D) -> void:
	var pits := StaticBody2D.new()
	pits.collision_layer = PIT_LAYER
	pits.collision_mask = 0
	add_child(pits)
	for t: Vector2i in grid:
		var pos := FloorGen.tile_to_pos(t)
		var s := Sprite2D.new()
		s.position = pos
		var shape := CollisionShape2D.new()
		var r := RectangleShape2D.new()
		r.size = Vector2(TILE, TILE)
		shape.shape = r
		shape.position = pos
		if grid[t] == "#":
			s.texture = theme["wall"]
			s.z_index = -5
			walls.add_child(shape)
		else:
			s.texture = T_PIT
			s.hframes = 2
			s.frame = 1 if grid.get(t + Vector2i.UP, "") == "o" else 0   # horní hrana jen na kraji jámy
			s.z_index = -8
			pits.add_child(shape)
		add_child(s)


## Ozdoby na podlaze (skvrny, palety, kaluže barvy, kabely …) – jen obrázky, nepřekáží.
func _build_decor() -> void:
	for d in data.get("decor", []):
		var s := Sprite2D.new()
		s.texture = theme["decor"]
		s.hframes = 4
		s.frame = d["frame"]
		s.position = d["pos"]
		s.flip_h = d["flip"]
		s.z_index = -9
		add_child(s)


## Poletující částice podle patra: prach, barevná mlha, jiskry z pecí, světélka dat.
func _build_ambient() -> void:
	var a: Dictionary = theme["ambient"]
	var p := CPUParticles2D.new()
	p.position = center
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = inside.size / 2.0
	p.amount = a["amount"] * data["cells"].size()
	p.lifetime = 5.0
	p.preprocess = 5.0                 # ať jsou částice vidět hned po příchodu
	p.direction = Vector2.UP
	p.spread = 180.0
	p.gravity = Vector2(0, a["gravity"])
	p.initial_velocity_min = a["speed"] * 0.3
	p.initial_velocity_max = a["speed"]
	var ramp := Gradient.new()            # pomalu se objeví a zase zmizí
	ramp.set_color(0, Color(1, 1, 1, 0))
	ramp.set_color(1, Color(1, 1, 1, 0))
	ramp.add_point(0.3, Color.WHITE)
	ramp.add_point(0.7, Color.WHITE)
	p.color_ramp = ramp
	p.color = a["color"]
	p.z_index = 3
	add_child(p)


## Výstražný rám kolem dveří k bossovi: sloupy s pruhy a lampami, které pomalu pulzují.
func _build_boss_frame(dir: Vector2i, center: Vector2) -> void:
	var f := Sprite2D.new()
	f.texture = T_BOSS_FRAME
	f.position = center
	f.rotation = DOOR_ROTATION[dir]
	f.z_index = -4
	add_child(f)
	var pulse := f.create_tween().set_loops()
	pulse.tween_property(f, "modulate", Color(1.5, 1.5, 1.5), 0.6)
	pulse.tween_property(f, "modulate", Color.WHITE, 0.6)


func _build_door(index: int, pos: Vector2) -> void:
	var door: Dictionary = data["doors"][index]
	var dir: Vector2i = door["dir"]
	var s := Sprite2D.new()
	s.texture = T_DOOR_OPEN
	s.position = pos
	s.rotation = DOOR_ROTATION[dir]
	s.z_index = -5
	add_child(s)
	_door_sprites[index] = s
	if _hidden(door):                     # tajné dveře: zatím vypadají jako prasklá zeď
		s.texture = theme["wall"]
		s.rotation = 0.0
		var crack := Sprite2D.new()
		crack.texture = T_CRACK
		crack.position = pos
		crack.z_index = -4
		add_child(crack)
		_cracks[index] = crack
	if door["boss"]:
		_build_boss_frame(dir, pos)
	# zábrana, která drží dveře zavřené, dokud jsou v místnosti nepřátelé
	var blocker := StaticBody2D.new()
	blocker.collision_layer = 1
	var bshape := CollisionShape2D.new()
	var br := RectangleShape2D.new()
	br.size = Vector2(TILE, TILE)
	bshape.shape = br
	blocker.position = pos
	blocker.add_child(bshape)
	add_child(blocker)
	_door_blockers[index] = bshape
	# průchod: když do něj robot vejde a dveře jsou otevřené, jde se do vedlejší místnosti
	var trigger := Area2D.new()
	trigger.collision_layer = 0
	trigger.collision_mask = 2
	var tshape := CollisionShape2D.new()
	var tr := RectangleShape2D.new()
	tr.size = Vector2(TILE, TILE) - Vector2(abs(dir.x), abs(dir.y)) * 6.0
	tshape.shape = tr
	trigger.position = pos + Vector2(dir) * 3.0
	trigger.add_child(tshape)
	trigger.body_entered.connect(func(body):
		if body.is_in_group("player") and not body.is_dead() and doors_open and not _hidden(door):
			door_entered.emit(door))
	add_child(trigger)


## Pro pomocníka u dveří (player.gd): když robot jde k otevřeným dveřím a je
## blízko, vrátí, o kolik je vedle středu průchodu. Jinak vrátí Vector2.ZERO.
func door_offset(body_pos: Vector2, move: Vector2) -> Vector2:
	if not doors_open:
		return Vector2.ZERO
	for i in _door_sprites:
		if _hidden(data["doors"][i]):
			continue
		var d := Vector2(data["doors"][i]["dir"])
		if move.dot(d) < 0.3:                      # robot nejde směrem k těmto dveřím
			continue
		var to_door: Vector2 = _door_sprites[i].position - body_pos
		var ahead := to_door.dot(d)                # jak daleko jsou dveře před robotem
		var beside := to_door - d * ahead          # o kolik je robot vedle středu dveří
		if ahead > -4.0 and ahead < 40.0 and beside.length() < 13.0:
			return beside
	return Vector2.ZERO


func _set_doors(open: bool, with_sound: bool) -> void:
	doors_open = open
	for i in _door_sprites:
		if _hidden(data["doors"][i]):         # neodhalené tajné dveře zůstanou zdí
			_door_blockers[i].set_deferred("disabled", false)
			continue
		if data["doors"][i]["boss"]:          # dveře k bossovi: červené pruhy a lebka
			_door_sprites[i].texture = T_BOSS_OPEN if open else T_BOSS_CLOSED
		else:
			_door_sprites[i].texture = T_DOOR_OPEN if open else T_DOOR_CLOSED
		_door_blockers[i].set_deferred("disabled", open)
	if with_sound:
		Sfx.play("door")


func _hidden(door: Dictionary) -> bool:
	return door.get("secret", false) and not door.get("found", false)


## EMP vybuchl: když je blízko prasklé zdi, tajné dveře se odhalí (a otevřou se,
## když je místnost vyčištěná). Odhalená tajná místnost se ukáže i na minimapě.
func reveal_secret(pos: Vector2, radius: float) -> void:
	for i in _cracks.keys():
		var door: Dictionary = data["doors"][i]
		if _door_sprites[i].position.distance_to(pos) > radius + 12.0:
			continue
		door["found"] = true
		_cracks[i].queue_free()
		_cracks.erase(i)
		_door_sprites[i].rotation = DOOR_ROTATION[door["dir"]]
		_set_doors(doors_open, false)
		Sfx.play("explode")
		Sfx.play("door")
		Fx.sparks(self, _door_sprites[i].position, "white", 20, 90.0)
		shake(4.0)
		if game:
			game.rooms[door["cell"] + door["dir"]]["found"] = true
			game.hud.update_map(game.rooms, game.current)
			game.hud.show_banner(tr("Tajná místnost!"), 2.0)
			Stats.secrets_found += 1
			game.check_garage()


func _add_crate(pos: Vector2, steel := false) -> void:
	var crate := CRATE.new()
	crate.setup(pos, self, steel)
	add_child(crate)


## Bedna je rozbitá (rozstřílená nebo od EMP): zmizí i z dat místnosti,
## aby tu po návratu už nebyla, a občas z ní vypadne šroub.
func break_crate(crate: Node2D) -> void:
	if not is_instance_valid(crate) or crate.is_queued_for_deletion():
		return
	var pos: Vector2 = crate.position
	data["crates"].erase(pos)
	set_free(pos)
	if crate.steel:                     # ocelová bedna (jen EMP): lepší kořist
		data["steel"].erase(pos)
		Sfx.play("crate", -2.0, 0.4)
		Fx.sparks(self, pos, "white", 16, 90.0)
		Fx.sparks(self, pos, "violet", 8, 60.0)
		crate.queue_free()
		drop("screw", pos + Vector2(-4, 0))
		drop("screw", pos + Vector2(4, 0))
		if randf() < 0.2:
			spawn_item(pos)
		else:
			drop(["battery", "emp"].pick_random(), pos + Vector2(0, 4))
		return
	Sfx.play("crate", -2.0)
	Fx.sparks(self, pos, "wood", 14, 80.0)
	Fx.sparks(self, pos, "yellow", 4, 50.0)
	crate.queue_free()
	if randf() < RARE_ITEM_CRATE:
		spawn_item(pos)
	elif randf() < 0.25:
		drop("screw", pos)


func _add_pickup(p: Dictionary) -> void:
	var node := PICKUP.new()
	node.setup(p)
	node.collected.connect(func(n): data["pickups"].erase(n.data))
	add_child(node)


## Nová věc na zemi (zapíše se i do dat, aby tu zůstala, když hráč odejde a vrátí se).
func drop(kind: String, pos: Vector2) -> void:
	var p := {"kind": kind, "pos": _free_spot(pos), "price": 0}
	data["pickups"].append(p)
	call_deferred("_add_pickup", p)   # odloženě: může se volat uprostřed fyziky


func _add_pedestal(item: Dictionary) -> void:
	var ped := PEDESTAL.new()
	ped.setup(item)
	ped.taken.connect(_on_item_taken)
	add_child(ped)


## Nový předmět zdarma na podstavci (vzácně z bedny nebo za vyčištění, vždy po bossovi).
## Bez `id` se vybere náhodně, přednostně takový, který robot ještě nemá.
func spawn_item(pos: Vector2, id := "") -> void:
	if id == "":
		var rng := RandomNumberGenerator.new()
		rng.randomize()
		id = Items.pick(1, player.items, rng)[0]
	var item := {"id": id, "pos": _free_spot(pos), "price": 0}
	data["items"].append(item)
	call_deferred("_add_pedestal", item)
	Fx.sparks(self, item["pos"], "turquoise", 16, 70.0)


## Najde místo pro věc na zemi: uvnitř místnosti a ne v bedně ani na podstavci,
## jinak by na ni robot nedosáhl. Když je místo obsazené, vezme nejbližší volnou dlaždici.
func _free_spot(pos: Vector2) -> Vector2:
	pos = pos.clamp(Vector2(TILE + 8, TILE + 8), Vector2((w - 1) * TILE - 8, (h - 1) * TILE - 8))
	if not _blocked(pos):
		return pos
	var best := pos
	var best_dist := INF
	for x in range(1, w - 1):
		for y in range(1, h - 1):
			var c := Vector2(x * TILE + TILE / 2.0, y * TILE + TILE / 2.0)
			if not _blocked(c) and c.distance_to(pos) < best_dist:
				best = c
				best_dist = c.distance_to(pos)
	return best


## true, když by věc na tomhle místě ležela v bedně nebo na podstavci s předmětem.
func _blocked(pos: Vector2) -> bool:
	var t := Vector2i(pos / TILE)
	if grid.has(t) or (not reach.is_empty() and not reach.has(t)):    # zeď, jáma, ostrůvek
		return true
	for crate_pos in data["crates"] + data.get("steel", []) + data.get("barrels", []):
		if absf(crate_pos.x - pos.x) < 14.0 and absf(crate_pos.y - pos.y) < 14.0:
			return true
	for item in data["items"]:
		if item["pos"].distance_to(pos) < 14.0:
			return true
	return false


func _add_hatch() -> void:
	var hatch := Area2D.new()
	hatch.position = center + Vector2(0, 16)
	hatch.collision_layer = 32
	hatch.collision_mask = 2
	var s := Sprite2D.new()
	s.texture = T_HATCH
	s.z_index = -4
	hatch.add_child(s)
	var shape := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(10, 10)
	shape.shape = r
	hatch.add_child(shape)
	add_child(hatch)
	# sestoupit se dá jen tlačítkem „vzít“ (F / RB), ať robot nespadne dolů omylem při sbírání odměny
	var hint := Label.new()
	hint.label_settings = Fx.small_text(Color(0.85, 0.95, 1.0), 6)
	hint.position = Vector2(-50, -22)
	hint.size = Vector2(100, 10)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.z_index = 20
	hint.visible = false
	hatch.add_child(hint)
	hatch.set_meta("hint", hint)
	_hatch = hatch


# ---------- události ----------

func _on_enemy_died(enemy: Node2D) -> void:
	_alive -= 1
	if enemy.elite:                     # elitní nepřítel vždy nechá šroub navíc
		drop("screw", enemy.position + Vector2(4, 0))
	if enemy.champion != "":            # šampion vždy nechá baterii nebo EMP
		drop(["battery", "emp"].pick_random(), enemy.position + Vector2(-4, 0))
	var r := randf()
	if r < 0.28:
		drop("screw", enemy.position)
	elif r < 0.34:
		drop("battery", enemy.position)
	if _alive <= 0:
		_on_cleared()


func _on_cleared() -> void:
	if data["cleared"]:
		return
	data["cleared"] = true
	Stats.rooms_cleared += 1
	_set_doors(true, true)
	# odměna za vyčištění místnosti
	var r := randf()
	if r < 0.25:
		drop("screw", center)
	elif r < 0.37:
		drop("battery", center)
	elif r < 0.45:
		drop("emp", center)
	if randf() < RARE_ITEM_ROOM:
		spawn_item(center + Vector2(0, -16))
	cleared.emit()


func _on_boss_died(_boss: Node2D) -> void:
	_alive = 0
	for m in get_tree().get_nodes_in_group("minions"):   # pomocníci bosse zmizí s ním
		m.count_kill = false
		m.die.call_deferred()
	data["cleared"] = true
	Stats.rooms_cleared += 1
	if game and game.has_method("on_boss_defeated"):
		game.on_boss_defeated()
	for i in 3:
		drop("screw", _boss.position + Vector2(randf_range(-16, 16), randf_range(-10, 10)))
	drop("battery", _boss.position + Vector2(0, 14))
	# za chvíli se otevřou dveře a objeví se poklop do dalšího patra
	# (Timer je dítětem místnosti, takže když místnost zmizí, zmizí s ní)
	var timer := Timer.new()
	timer.one_shot = true
	timer.wait_time = 1.0
	timer.timeout.connect(_after_boss)
	add_child(timer)
	timer.start()


## Tajný boss poražen: odměna je tajný předmět uprostřed, baterie a šrouby. Poklop se neobjeví.
func _on_secret_boss_died(_boss: Node2D) -> void:
	_alive = 0
	for m in get_tree().get_nodes_in_group("minions"):
		m.count_kill = false
		m.die.call_deferred()
	data["cleared"] = true
	if game and game.has_method("on_secret_boss_defeated"):
		game.on_secret_boss_defeated()
	for i in 5:
		drop("screw", _boss.position + Vector2(randf_range(-20, 20), randf_range(-12, 12)))
	drop("battery", _boss.position + Vector2(-10, 14))
	drop("battery", _boss.position + Vector2(10, 14))
	var timer := Timer.new()
	timer.one_shot = true
	timer.wait_time = 1.0
	timer.timeout.connect(func():
		_set_doors(true, true)
		if data.has("reward"):
			spawn_item(center, data["reward"])
			data.erase("reward"))
	add_child(timer)
	timer.start()


func _after_boss() -> void:
	_set_doors(true, true)
	data["hatch"] = true
	_add_hatch()
	if data.has("boss_item"):           # odměna za bosse: předmět zdarma nad poklopem
		spawn_item(center + Vector2(0, -40), data["boss_item"])
		data.erase("boss_item")
	cleared.emit()


func _on_item_taken(ped: Node2D) -> void:
	data["items"].erase(ped.data)
	# pokladová místnost: vzal si jeden předmět, ostatní na výběr zmizí
	if ped.data.get("choice", false):
		for other in get_children():
			if other != ped and other.get_script() == PEDESTAL and other.data.get("choice", false):
				data["items"].erase(other.data)
				Fx.sparks(self, other.position, "white", 10, 50.0)
				other.queue_free()
	if game and game.has_method("on_item_taken"):
		game.on_item_taken(ped.data["id"])


## Poklop: když u něj robot stojí, ukáže se nápověda; tlačítkem „vzít“ sestoupí.
func _process(_delta: float) -> void:
	if _hatch == null:
		return
	var hint: Label = _hatch.get_meta("hint")
	var p: Node2D = Fx.nearest_robot(_hatch)
	var near := p != null and _hatch.global_position.distance_to(p.global_position) < 16.0
	if near:
		hint.text = tr("%s: sestoupit") % Controls.key_name("interact", Controls.using_pad, p.who)
	hint.visible = near
	if near and Input.is_action_just_pressed(p.act("interact")):
		hatch_entered.emit()



# ---------- hledání cesty ----------

func _build_nav() -> void:
	_nav_ground = _new_nav(true)
	_nav_air = _new_nav(false)


func _new_nav(ground: bool) -> AStarGrid2D:
	var nav := AStarGrid2D.new()
	nav.region = Rect2i(0, 0, w, h)
	nav.cell_size = Vector2(TILE, TILE)
	nav.offset = Vector2(TILE / 2.0, TILE / 2.0)
	nav.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	nav.update()
	for x in w:
		for y in h:
			if x == 0 or y == 0 or x == w - 1 or y == h - 1:
				nav.set_point_solid(Vector2i(x, y))
	for t: Vector2i in grid:
		if grid[t] == "#" or ground:
			nav.set_point_solid(t)
	for pos in data["crates"] + data.get("steel", []) + data.get("barrels", []):
		nav.set_point_solid(Vector2i(pos / TILE))
	return nav


## Rozbitá bedna nebo sud: dlaždice je pro hledání cesty zase volná.
func set_free(pos: Vector2) -> void:
	for nav in [_nav_ground, _nav_air]:
		if nav:
			nav.set_point_solid(Vector2i(pos / TILE), false)


## Kterým směrem má nepřítel jít, aby se dostal k cíli. Když mu nic nestojí v cestě,
## jde rovnou; jinak obejde zdi, jámy (pozemní) a bedny po nejkratší cestě (A*).
func step_dir(from: Vector2, to: Vector2, flying := false) -> Vector2:
	var direct := from.direction_to(to)
	var nav := _nav_air if flying else _nav_ground
	if nav == null or _clear_line(from, to, nav):
		return direct
	var a := Vector2i(from / TILE)
	var b := Vector2i(to / TILE)
	if not nav.region.has_point(a) or not nav.region.has_point(b) or nav.is_point_solid(a) or nav.is_point_solid(b):
		return direct
	var path := nav.get_point_path(a, b)
	if path.size() < 2:
		return direct
	return from.direction_to(path[1])


## Vede rovná čára (široká jako nepřítel) jen přes volné dlaždice?
func _clear_line(from: Vector2, to: Vector2, nav: AStarGrid2D) -> bool:
	var length := from.distance_to(to)
	var side := from.direction_to(to).orthogonal() * 5.0
	var steps := int(length / 6.0) + 1
	for i in steps + 1:
		var p := from.lerp(to, float(i) / steps)
		for o in [Vector2.ZERO, side, -side]:
			var t := Vector2i((p + o) / TILE)
			if nav.region.has_point(t) and nav.is_point_solid(t):
				return false
	return true


## Je na tomhle místě jáma? (raketové boty: robot nesmí přistát v jámě)
func is_pit(pos: Vector2) -> bool:
	return grid.get(Vector2i((pos / TILE).floor()), "") == "o"


## Střed nejbližší dlaždice podlahy (bez zdi a jámy; ostrůvek se počítá).
func nearest_floor(pos: Vector2) -> Vector2:
	var best := center
	var best_dist := INF
	for x in range(1, w - 1):
		for y in range(1, h - 1):
			var t := Vector2i(x, y)
			var c := FloorGen.tile_to_pos(t)
			if not grid.has(t) and c.distance_to(pos) < best_dist:
				best = c
				best_dist = c.distance_to(pos)
	return best


## Zastaví tohle místo střelu? (obvodová nebo vnitřní zeď – pro gumové pouzdro)
func blocks_bullets(pos: Vector2) -> bool:
	var t := Vector2i((pos / TILE).floor())
	return t.x <= 0 or t.y <= 0 or t.x >= w - 1 or t.y >= h - 1 or grid.get(t, "") == "#"
