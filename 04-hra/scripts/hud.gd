extends CanvasLayer
## Horní lišta během hry: baterie (životy), šrouby, EMP nálože, název patra,
## živé statistiky pokusu (zničení nepřátelé, DPS), minimapa, ukazatel životů bosse
## a krátké zprávy.

const T_CELL_FULL := preload("res://assets/sprites/hud_cell_full.png")
const T_CELL_EMPTY := preload("res://assets/sprites/hud_cell_empty.png")
const T_SCREW := preload("res://assets/sprites/pickup_screw.png")
const T_EMP := preload("res://assets/sprites/pickup_emp.png")
const MINIMAP := preload("res://scripts/minimap.gd")

var screws_label: Label
# každý robot má svůj panel: {"cells", "emp_icon", "emps", "emp_bar", "boots_icon", "boots_bar", "player"}
# (raketové boty: ikonka a proužek nabíjení se ukážou, jen když je robot má)
var _panels: Array = []
var _p2_box: Control             # panel 2. hráče (vpravo vedle minimapy), jen ve hře ve dvou
var title_label: Label
var run_label: Label
var banner: Label
var hint_label: Label
var minimap: Control
var boss_box: Control
var boss_bar: ProgressBar
var boss_name: Label
var boss: Node
var _banner_tween: Tween


func _ready() -> void:
	layer = 5
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	# pevné pozadí horní lišty: velká místnost se posouvá a nesmí pod lištou prosvítat
	var bar := ColorRect.new()
	bar.color = ProjectSettings.get_setting("rendering/environment/defaults/default_clear_color")
	bar.position = Vector2.ZERO
	bar.size = Vector2(384, 40)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# spodní hrana lišty: výstražný pruh (jako v menu)
	bar.draw.connect(func(): preload("res://scripts/menu_bg.gd").draw_stripes(bar, Rect2(0, 38, 384, 2), 0.0))
	root.add_child(bar)

	var screw_icon := TextureRect.new()
	screw_icon.texture = T_SCREW
	screw_icon.position = Vector2(8, 20)
	root.add_child(screw_icon)
	screws_label = _label(root, Vector2(19, 18), "0")       # šrouby jsou společné pro oba roboty
	_panels.append(_panel(root, 32, false))
	_p2_box = Control.new()
	_p2_box.visible = false
	root.add_child(_p2_box)
	_panels.append(_panel(_p2_box, 262, true))

	title_label = _label(root, Vector2(92, 4), "PATRO 1 · SKLAD", 8, Color(0.85, 0.88, 0.95))
	title_label.size = Vector2(200, 10)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	run_label = _label(root, Vector2(92, 15), "", 6, Color(0.55, 0.6, 0.68))
	run_label.size = Vector2(200, 10)
	run_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	boss_box = Control.new()
	boss_box.position = Vector2(132, 26)
	boss_box.visible = false
	root.add_child(boss_box)
	boss_name = _label(boss_box, Vector2(-30, -2), "KLADIVO", 6, Color(1, 0.55, 0.3))
	boss_name.size = Vector2(60, 8)
	boss_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	boss_bar = ProgressBar.new()
	boss_bar.show_percentage = false
	boss_bar.position = Vector2(34, 1)
	boss_bar.size = Vector2(86, 5)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.1, 0.1, 0.13)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.9, 0.38, 0.17)
	boss_bar.add_theme_stylebox_override("background", bg)
	boss_bar.add_theme_stylebox_override("fill", fill)
	boss_box.add_child(boss_bar)

	minimap = MINIMAP.new()
	minimap.position = Vector2(322, 5)
	minimap.size = Vector2(56, 35)
	root.add_child(minimap)

	banner = _label(root, Vector2(56, 52), "", 8, Color(1, 1, 1))
	banner.size = Vector2(272, 24)
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner.modulate.a = 0.0

	hint_label = _label(root, Vector2(56, 26), "", 6, Color(0.7, 0.75, 0.82))
	hint_label.size = Vector2(272, 10)
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Controls.device_changed.connect(func(_pad): _refresh_hint())


## Články, EMP a boty jednoho robota. x = kde začíná řádek s EMP; right = články zarovnané doprava
## (panel 2. hráče končí u minimapy a má oranžovou značku „2“).
func _panel(root: Control, x: float, right: bool) -> Dictionary:
	var d := {}
	var cells := HBoxContainer.new()
	cells.add_theme_constant_override("separation", 2)
	cells.position = Vector2(8, 6)
	if right:
		cells.alignment = BoxContainer.ALIGNMENT_END
		cells.position = Vector2(196, 6)
		cells.size = Vector2(120, 10)
		_label(root, Vector2(x - 10, 18), "2", 8, Color(1.0, 0.6, 0.2))
	root.add_child(cells)
	d["cells"] = cells
	var emp_icon := TextureRect.new()
	emp_icon.texture = T_EMP
	emp_icon.position = Vector2(x + 8, 19)
	root.add_child(emp_icon)
	d["emp_icon"] = emp_icon
	d["emps"] = _label(root, Vector2(x + 21, 18), "1")
	# proužek pod ikonou: jak daleko je nabíjení EMP nálože
	var ebg := StyleBoxFlat.new()
	ebg.bg_color = Color(0.1, 0.1, 0.13)
	d["emp_bar"] = _bar(root, Vector2(x + 8, 31), ebg, Color(0.55, 0.36, 0.9))
	var boots_icon := TextureRect.new()
	boots_icon.texture = Items.ALL["boots"]["icon"]
	boots_icon.position = Vector2(x + 36, 17)
	boots_icon.scale = Vector2(0.75, 0.75)
	boots_icon.visible = false
	root.add_child(boots_icon)
	d["boots_icon"] = boots_icon
	d["boots_bar"] = _bar(root, Vector2(x + 37, 31), ebg, Color(1.0, 0.6, 0.2))
	d["boots_bar"].visible = false
	return d


func _bar(root: Control, pos: Vector2, bg: StyleBox, color: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.max_value = 1.0
	bar.position = pos
	bar.size = Vector2(10, 2)
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fill)
	root.add_child(bar)
	return bar


func _label(parent: Node, pos: Vector2, text: String, size := 8, color := Color.WHITE) -> Label:
	var l := Label.new()
	l.text = text
	l.position = pos
	l.label_settings = Fx.small_text(color, size)
	parent.add_child(l)
	return l


func _process(_delta: float) -> void:
	run_label.text = tr("Zničeno: %d   DPS: %.1f") % [Stats.kills, Stats.dps()]
	if boss_box.visible:
		if is_instance_valid(boss):
			boss_bar.value = boss.hp
		else:
			boss_box.visible = false
			title_label.visible = true
	# EMP: číslo = kolik náloží jde položit hned, proužek = nabíjení
	for d in _panels:
		if not is_instance_valid(d.get("player")):       # robot už zmizel (konec pokusu)
			continue
		var p: Node = d["player"]
		var usable: int = p.emps + (1 if p.emp_charge >= 1.0 else 0)
		d["emps"].text = str(usable)
		d["emp_bar"].value = p.emp_charge
		d["emp_icon"].modulate = Color.WHITE if usable > 0 else Color(0.45, 0.45, 0.5)
		d["boots_icon"].visible = p.boots
		d["boots_bar"].visible = p.boots
		d["boots_bar"].value = p.boost_charge
		d["boots_icon"].modulate = Color.WHITE if p.boost_charge >= 1.0 else Color(0.45, 0.45, 0.5)


func set_floor(level: int) -> void:
	title_label.text = FloorGen.title(level)


func update_player(player: Node) -> void:
	var d: Dictionary = _panels[player.who]
	d["player"] = player
	var box: HBoxContainer = d["cells"]
	for c in box.get_children():
		c.queue_free()
	for i in player.max_cells:
		var t := TextureRect.new()
		t.texture = T_CELL_FULL if i < player.cells else T_CELL_EMPTY
		t.modulate = Color(0.5, 0.5, 0.55) if player.is_dead() else Color.WHITE
		box.add_child(t)
	screws_label.text = str(player.screws)


## Hra ve dvou: ukáže panel 2. hráče.
func set_coop(on: bool) -> void:
	_p2_box.visible = on
	_panels[1].erase("player")


func update_map(rooms: Dictionary, current: Vector2i) -> void:
	minimap.update_map(rooms, current)


func show_boss(the_boss: Node) -> void:
	boss = the_boss
	boss_name.text = boss.title()
	boss_bar.max_value = boss.max_hp if boss.max_hp > 0.0 else boss.hp
	boss_bar.value = boss.hp
	boss_box.visible = true
	title_label.visible = false


func hide_boss() -> void:
	boss = null
	boss_box.visible = false
	title_label.visible = true


## Krátká zpráva uprostřed nahoře (např. název sebraného předmětu).
func show_banner(text: String, seconds := 2.5) -> void:
	banner.text = text
	if _banner_tween:
		_banner_tween.kill()
	banner.modulate.a = 1.0
	_banner_tween = create_tween()
	_banner_tween.tween_interval(seconds)
	_banner_tween.tween_property(banner, "modulate:a", 0.0, 0.5)


func show_hint(visible_now: bool) -> void:
	hint_label.visible = visible_now
	_refresh_hint()


func _refresh_hint() -> void:
	hint_label.text = Controls.hint()
	hint_label.position.y = 42.0 if Controls.coop else 26.0     # ve hře ve dvou je v liště panel 2. hráče
