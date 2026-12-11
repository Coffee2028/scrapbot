extends Node2D
## Hlavní skript hry. Řídí, co se děje: hlavní menu → hra → pauza → konec pokusu.
## Na začátku pokusu nechá vygenerovat patro (floor_gen.gd), zobrazuje vždy jednu
## místnost (room.gd) a při průchodu dveřmi robota přenese do vedlejší místnosti.
## Poklop za bossem vede do dalšího, těžšího patra – pokus končí až zničením robota.

const ROOM := preload("res://scripts/room.gd")
const PLAYER := preload("res://scripts/player.gd")
const HUD := preload("res://scripts/hud.gd")
const MENUS := preload("res://scripts/menus.gd")
const GARAGE := preload("res://scripts/garage.gd")

const VIEW := Rect2(0, 40, 384, 176)     # kde je vidět místnost: celá šířka pod horní lištou
const START_POS := Vector2(136, 88)      # střed startovní (malé) místnosti
# kam se robot postaví v nové místnosti podle toho, kterým směrem šel
# (u velké místnosti se k tomu přičte posun políčka, do kterého vešel)
const ENTRY_POS := {
	Vector2i.UP: Vector2(136, 147),
	Vector2i.DOWN: Vector2(136, 29),
	Vector2i.LEFT: Vector2(243, 88),
	Vector2i.RIGHT: Vector2(29, 88),
}

enum State { TITLE, PLAYING, PAUSED, OVER }

var state := State.TITLE
var rng := RandomNumberGenerator.new()
var rooms := {}                  # data celého patra (z FloorGen)
var current := Vector2i.ZERO     # souřadnice aktuální místnosti v mřížce
var level := 1                   # číslo patra (jde se donekonečna)
var room: Node2D
var player: CharacterBody2D      # 1. hráč (místnosti a menu pracují s ním)
var players: Array = []          # všichni roboti: 1, nebo 2 ve hře ve dvou
var coop := false                # hra ve dvou na jedné obrazovce
var world: Node2D                # obsahuje místnost a robota; při otřesu se posouvá
var hud: CanvasLayer
var menus: CanvasLayer
var fade: ColorRect
var _shake := 0.0
var _scroll := Vector2.ZERO      # kamera: kolik pixelů místnosti je odsunuto doleva / nahoru
var _moving := false
var shield_hint := false         # nápověda ke Štítovému dronu už se v tomhle pokusu ukázala


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS         # menu musí fungovat i při pauze
	world = Node2D.new()
	world.position = VIEW.position
	world.y_sort_enabled = true                     # kdo je níž, je vykreslen před ostatními
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(world)

	hud = HUD.new()
	hud.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(hud)
	menus = MENUS.new()
	add_child(menus)
	var fade_layer := CanvasLayer.new()
	fade_layer.layer = 20
	add_child(fade_layer)
	fade = ColorRect.new()
	fade.color = Color(0.03, 0.03, 0.05)
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade.modulate.a = 0.0
	fade_layer.add_child(fade)

	menus.play_pressed.connect(start_run)
	menus.coop_pressed.connect(start_run.bind(true))
	menus.resume_pressed.connect(resume)
	menus.restart_pressed.connect(_restart)
	menus.menu_pressed.connect(go_to_menu)
	menus.quit_pressed.connect(func(): get_tree().quit())
	Settings.changed.connect(_on_settings_changed)
	go_to_menu()


func _process(delta: float) -> void:
	# kamera: ve velké místnosti plynule sleduje robota
	if room and is_instance_valid(player):
		var target := _camera_target()
		_scroll = _scroll.lerp(target, 1.0 - exp(-8.0 * delta))
		if coop:                         # ve hře ve dvou nesmí nikdo utéct z obrazovky
			for p in players:
				p.leash = Rect2(target, VIEW.size).grow_individual(-8, -14, -8, -8)
	var offset := Vector2.ZERO
	# otřes obrazovky: náhodně posuneme celý svět a postupně se uklidní
	if _shake > 0.0:
		_shake = move_toward(_shake, 0.0, 22.0 * delta)
		offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _shake
	world.position = (VIEW.position - _scroll + offset).round()


## Kam se má kamera dívat. Malá místnost je uprostřed obrazovky; velká se posouvá
## za robotem (ve hře ve dvou za středem mezi živými roboty), ale nikdy neukáže nic mimo místnost.
func _camera_target() -> Vector2:
	var target := Vector2.ZERO
	var alive := players.filter(func(p): return not p.is_dead())
	if alive.is_empty():
		alive = players
	var focus := Vector2.ZERO
	for p in alive:
		focus += p.position / alive.size()
	for axis in 2:
		var room_len: float = room.size_px[axis]
		var view_len: float = VIEW.size[axis]
		if room_len <= view_len:
			target[axis] = (room_len - view_len) / 2.0          # záporné = místnost uprostřed
		else:
			target[axis] = clampf(focus[axis] - view_len / 2.0, 0.0, room_len - view_len)
	return target


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F11:
		Settings.set_value("fullscreen", not Settings.fullscreen)
		return
	if state == State.OVER and event.is_action_pressed("restart"):
		_restart()                      # rychlý restart po zničení robota
		return
	if event.is_action_pressed("pause"):
		if state == State.PLAYING:
			pause()
		elif state == State.PAUSED:
			resume()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		Stats.end_run("vzdal")       # i zavření okna se zapíše do statistik


# ---------- průběh pokusu ----------

## two = true: hra ve dvou (tlačítko „2 HRÁČI“).
func start_run(two := false) -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	menus.hide_all()
	_clear_world()
	rng.randomize()
	level = 1
	shield_hint = false
	rooms = FloorGen.generate(rng, level)["rooms"]

	coop = two
	Controls.set_coop(two)
	hud.set_coop(two)
	for i in (2 if two else 1):
		var p := PLAYER.new()
		p.who = i
		if i == 1:
			p.partner = players[0]           # šrouby jsou společné
		p.stats_changed.connect(hud.update_player.bind(p))
		p.died.connect(_on_player_died.bind(p))
		world.add_child(p)
		players.append(p)
	player = players[0]

	Stats.start_run()
	hud.visible = true
	hud.hide_boss()
	hud.set_floor(level)
	for p in players:
		hud.update_player(p)
	_enter_room(Vector2i.ZERO, START_POS)
	state = State.PLAYING
	hud.show_banner("%s\n%s" % [tr(FloorTheme.of(level)["intro"]), tr(FloorTheme.of(level)["goal"])], 2.5)


func _restart() -> void:
	Stats.end_run("vzdal")          # když už pokus skončil, nic se nezapíše podruhé
	GARAGE.check()
	start_run(coop)


func go_to_menu() -> void:
	if state == State.PLAYING or state == State.PAUSED:
		Stats.end_run("vzdal")
		GARAGE.check()                  # odměny se pak ukážou v Garáži
	get_tree().paused = false
	Engine.time_scale = 1.0
	_clear_world()
	Controls.set_coop(false)
	hud.visible = false
	state = State.TITLE
	menus.show_title()
	Sfx.music("sklad")


func pause() -> void:
	state = State.PAUSED
	get_tree().paused = true
	menus.show_pause(player)


func resume() -> void:
	state = State.PLAYING
	get_tree().paused = false
	menus.hide_all()


func shake(amount: float) -> void:
	if Settings.shake:
		_shake = maxf(_shake, amount)


## Po změně jazyka přepíšeme texty v horní liště, které se skládají z více částí.
func _on_settings_changed() -> void:
	if state == State.PLAYING or state == State.PAUSED:
		hud.set_floor(level)
		hud.show_hint(current == Vector2i.ZERO)


func _clear_world() -> void:
	for child in world.get_children():
		world.remove_child(child)
		child.queue_free()
	room = null
	player = null
	players.clear()


# ---------- místnosti ----------

func _enter_room(pos: Vector2i, player_pos: Vector2) -> void:
	if room:
		world.remove_child(room)
		room.queue_free()
	current = pos
	var data: Dictionary = rooms[pos]
	data["visited"] = true
	if data["type"] != "boss" or data["cleared"]:        # boss si pustí vlastní hudbu sám
		Sfx.music(FloorTheme.of(level)["music"])
	room = ROOM.new()
	room.build(data, player, self)
	room.door_entered.connect(_on_door_entered)
	room.hatch_entered.connect(_on_hatch_entered)
	world.add_child(room)
	for p in players:                     # ve hře ve dvou vejdou oba roboti spolu, kousek od sebe
		p.position = player_pos + (Vector2(-5.0 + 10.0 * p.who, 0.0) if coop else Vector2.ZERO)
		p.velocity = Vector2.ZERO
		p.room = room
		if p.is_dead() and coop:          # zničený robot se v nové místnosti vrátí s 1 článkem
			p.revive()
	_scroll = _camera_target()             # v nové místnosti kamera skočí rovnou na robota
	room.start()
	hud.update_map(rooms, current)
	hud.show_hint(pos == Vector2i.ZERO)
	match data["type"]:
		"treasure":
			if not data["items"].is_empty():
				hud.show_banner("Pokladová místnost: vyber si jeden předmět", 1.8)
		"shop":
			hud.show_banner("Obchod: plať šrouby", 1.5)


## Robot vešel do otevřených dveří: krátké ztmavnutí a přesun do vedlejší místnosti.
## door = {"cell", "dir"}: políčko, ze kterého odešel, a směr.
func _on_door_entered(door: Dictionary) -> void:
	if _moving or state != State.PLAYING:
		return
	_moving = true
	_lock(true)
	var tw := create_tween()
	tw.tween_property(fade, "modulate:a", 1.0, 0.12)
	var target: Vector2i = door["cell"] + door["dir"]
	var entry: Vector2 = ENTRY_POS[door["dir"]] + FloorGen.cell_offset(rooms[target], target)
	tw.tween_callback(_enter_room.bind(target, entry))
	tw.tween_property(fade, "modulate:a", 0.0, 0.15)
	tw.tween_callback(_finish_move)


func _finish_move() -> void:
	_moving = false
	_lock(false)


func _lock(on: bool) -> void:
	for p in players:
		if is_instance_valid(p):
			p.controls_locked = on


# ---------- události z místností ----------

func on_boss_appeared(boss: Node) -> void:
	hud.show_boss(boss)
	hud.show_banner(boss.title(), 1.5)
	Sfx.music("boss")


func on_boss_defeated() -> void:
	Sfx.play("boss_die")
	Sfx.music(FloorTheme.of(level)["music"])
	# všechny střely nepřátel a hozené pánve zmizí, ať robota nic nezabije po vítězství
	for b in get_tree().get_nodes_in_group("bullets"):
		if not b.from_player:
			b.pop()
	for lob in get_tree().get_nodes_in_group("lobs"):
		lob.queue_free()
	Controls.vibrate(0.8, 1.0, 0.6)
	shake(7.0)
	# krátké zpomalení času, ať je vidět, jak vozík vybuchuje
	Engine.time_scale = 0.3
	get_tree().create_timer(0.9, true, false, true).timeout.connect(func(): Engine.time_scale = 1.0)
	if coop:
		Stats.coop_boss_kills += 1
	Stats.boss_defeated()
	hud.show_banner(FloorTheme.of(level)["beaten"], 3.0)
	get_tree().create_timer(3.2, false).timeout.connect(check_garage)    # až zmizí nápis o bossovi


## Tajný boss PROTOTYP poražen: jako u bosse, jen bez poklopu, a zapíše se tajný rekord.
func on_secret_boss_defeated() -> void:
	Sfx.play("boss_die")
	Sfx.music(FloorTheme.of(level)["music"])
	for b in get_tree().get_nodes_in_group("bullets"):
		if not b.from_player:
			b.pop()
	Controls.vibrate(0.8, 1.0, 0.6)
	shake(7.0)
	Stats.secret_boss_defeated()
	hud.hide_boss()
	hud.show_banner(tr("PROTOTYP poražen! Tajný rekord zapsán."), 3.0)
	get_tree().create_timer(3.2, false).timeout.connect(check_garage)


## Garáž: když hráč právě splnil úspěch, ukáže se nápis s odměnou.
func check_garage() -> void:
	var fresh := GARAGE.check()
	if fresh.is_empty() or state != State.PLAYING:
		return
	var names := []
	for a in fresh:
		names.append(tr(GARAGE.part_name(a["unlock"][0], a["unlock"][1])))
	Sfx.play("record")
	hud.show_banner(tr("Odemčeno v Garáži: %s") % ", ".join(names), 3.0)


func on_item_taken(id: String) -> void:
	var item: Dictionary = Items.ALL[id]
	hud.show_banner("%s\n%s" % [tr(item["name"]), tr(item["desc"])], 2.5)


## Poklop: delší ztmavnutí a nové, těžší patro. Robot si nechá životy, šrouby i předměty.
func _on_hatch_entered() -> void:
	if _moving or state != State.PLAYING:
		return
	_moving = true
	_lock(true)
	Sfx.play("door")
	var tw := create_tween()
	tw.tween_property(fade, "modulate:a", 1.0, 0.4)
	tw.tween_callback(_next_floor)
	tw.tween_property(fade, "modulate:a", 0.0, 0.4)
	tw.tween_callback(_finish_move)


func _next_floor() -> void:
	level += 1
	Stats.next_floor()
	rooms = FloorGen.generate(rng, level, player.items)["rooms"]
	hud.hide_boss()
	hud.set_floor(level)
	_enter_room(Vector2i.ZERO, START_POS)
	var text := "%s\n%s" % [FloorGen.title(level), tr(FloorTheme.of(level)["intro"])]
	if FloorTheme.of(level) == FloorTheme.ALL[0]:        # začíná další kolo pater
		text += "\n" + tr("Továrna sílí: nepřátelé i bossové jsou tvrdší (%s)") % FloorTheme.mark(level).strip_edges()
	hud.show_banner(text, 3.0)
	get_tree().create_timer(3.2, false).timeout.connect(check_garage)


func _on_player_died(who: Node = null) -> void:
	if state != State.PLAYING:
		return
	if players.any(func(p): return not p.is_dead()):
		# hra ve dvou: druhý robot hraje dál, zničený se vrátí v další místnosti
		hud.show_banner(tr("%d. hráč zničen – vrátí se v další místnosti") % (who.who + 1), 2.5)
		return
	state = State.OVER
	Stats.end_run("smrt")
	menus.unlocks = GARAGE.check()      # nové odměny ukáže obrazovka konce
	Sfx.music("")
	shake(6.0)
	get_tree().create_timer(1.2, true, false, true).timeout.connect(func():
		if state == State.OVER:
			get_tree().paused = true
			menus.show_game_over())
