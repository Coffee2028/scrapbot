extends CanvasLayer
## Obrazovky mimo hru: hlavní menu, pauza, zničení robota (se známkami), rekordy,
## nastavení a ovládání.
## Ovládají se myší, klávesnicí (šipky + Enter) i ovladačem (D-pad + A).
## Esc nebo B na ovladači vrací z Nastavení a Ovládání o obrazovku zpět.
## Texty jsou česky; v angličtině je Godot přeloží sám (viz lang.gd).

signal play_pressed
signal coop_pressed          # hra ve dvou
signal resume_pressed
signal restart_pressed
signal menu_pressed
signal quit_pressed

const T_PLAYER := preload("res://assets/sprites/player.png")
const T_BUTTON := preload("res://assets/sprites/ui_button.png")   # 3 plechy: normální, vybraný, zmáčknutý
const MENU_BG := preload("res://scripts/menu_bg.gd")
const GARAGE := preload("res://scripts/garage.gd")
const TURQUOISE := Color(0.1, 0.9, 0.82)
const ORANGE := Color(0.95, 0.45, 0.17)
const GOLD := Color(1.0, 0.82, 0.25)
const ROBOT_Y := -2.0          # robot na úvodní obrazovce (uvnitř mezery pod nadpisem)

var screen: Control
var theme_res: Theme
var _robot: TextureRect
var _arm: ColorRect              # robot na úvodní obrazovce občas zamává
var _title: Label                # nápis SCRAPBOT – neon občas zabliká
var _t := 0.0
var _back := Callable()          # co udělá Esc / B / tlačítko ZPĚT na téhle obrazovce
var _settings_back := Callable() # odkud se přišlo do nastavení (hlavní menu nebo pauza)
var _player: Node                # robot – pro pauzu (předměty, šrouby)
var _waiting := {}               # obrazovka Ovládání: čeká se na novou klávesu / tlačítko
var unlocks: Array = []          # úspěchy splněné v posledním pokusu (ukáže je obrazovka konce)
var _garage_who := 0             # Garáž: čí vzhled se upravuje (1. / 2. hráč)


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme_res = _make_theme()


func _process(delta: float) -> void:
	_t += delta
	if is_instance_valid(_robot):
		_robot.position.y = ROBOT_Y + sin(_t * 2.5) * 3.0
		var wave := fmod(_t, 4.0) < 1.3                      # každé 4 s zamává
		var target := -2.5 + sin(_t * 14.0) * 0.45 if wave else 0.15
		_arm.rotation = lerpf(_arm.rotation, target, 1.0 - exp(-12.0 * delta))
	if is_instance_valid(_title):
		var f := fmod(_t, 5.0)                               # neon: dvě krátká bliknutí za 5 s
		_title.modulate.a = 0.45 if (f < 0.07 or (f > 0.15 and f < 0.2)) else 1.0


func _unhandled_input(event: InputEvent) -> void:
	if _back.is_valid() and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause")):
		get_viewport().set_input_as_handled()
		Sfx.play("blip")
		_back.call()


## Přemapování: další stisknutá klávesa (nebo tlačítko ovladače) se uloží k akci.
## Jiné zařízení nebo kliknutí myší přemapování zruší.
func _input(event: InputEvent) -> void:
	if _waiting.is_empty() or not event.is_pressed() or event.is_echo():
		return
	if Time.get_ticks_msec() - _waiting["since"] < 250:   # stisk, který přemapování spustil
		return
	var pad: bool = _waiting["pad"]
	var code := 0
	if not pad and event is InputEventKey:
		code = event.physical_keycode
	elif pad and event is InputEventJoypadButton:
		code = event.button_index + 1         # +1, ať tlačítko A (0) není „nic“
	elif not (event is InputEventKey or event is InputEventJoypadButton or event is InputEventMouseButton):
		return
	get_viewport().set_input_as_handled()
	var w := _waiting
	_waiting = {}
	if code > 0:
		Settings.set_binding(w["action"], pad, code - 1 if pad else code)
	show_controls(w["focus"])


func hide_all() -> void:
	if is_instance_valid(screen):
		screen.queue_free()
	screen = null


# ---------- obrazovky ----------

func show_title() -> void:
	var box := _new_screen(Color(0.04, 0.045, 0.065, 1.0))
	box.add_theme_constant_override("separation", 2)     # 4 tlačítka + 2 řádky textu se musí vejít
	_title = _text(box, "SCRAPBOT", 26, TURQUOISE)
	_text(box, "CESTA DO JÁDRA", 8, Color(0.7, 0.75, 0.82))
	# robot leží uvnitř mezery, takže se s ní posune, i když v menu přibude tlačítko
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 33)
	box.add_child(gap)
	_robot = TextureRect.new()
	_robot.texture = T_PLAYER
	_robot.size = Vector2(32, 32)
	_robot.stretch_mode = TextureRect.STRETCH_SCALE
	_robot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_robot.position = Vector2(176, ROBOT_Y)
	gap.add_child(_robot)
	_arm = ColorRect.new()                     # ruka: ocelová tyčka s dlaní, točí se v rameni
	_arm.color = Color(0.42, 0.45, 0.5)
	_arm.size = Vector2(3, 9)
	_arm.position = Vector2(26, 15)
	_arm.pivot_offset = Vector2(1.5, 0)
	var hand := ColorRect.new()
	hand.color = Color(0.1, 0.9, 0.82)
	hand.size = Vector2(4, 3)
	hand.position = Vector2(-0.5, 8)
	_arm.add_child(hand)
	_robot.add_child(_arm)
	# HRÁT a 2 HRÁČI vedle sebe (dohromady stejně široké jako ostatní tlačítka)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 4)
	box.add_child(row)
	var play := _button(row, "HRÁT", play_pressed)
	play.custom_minimum_size.x = 58
	_button(row, "2 HRÁČI", coop_pressed).custom_minimum_size.x = 58
	var row2 := HBoxContainer.new()
	row2.alignment = BoxContainer.ALIGNMENT_CENTER
	row2.add_theme_constant_override("separation", 4)
	box.add_child(row2)
	var rec := _button(row2, "REKORDY", Signal())
	rec.pressed.connect(show_records)
	rec.custom_minimum_size.x = 58
	var gar := _button(row2, "GARÁŽ", Signal())
	gar.pressed.connect(show_garage)
	gar.custom_minimum_size.x = 58
	_button(box, "NASTAVENÍ", Signal()).pressed.connect(_open_settings.bind(show_title))
	_button(box, "KONEC", quit_pressed)
	var info := tr("Pokusů celkem: %d") % Stats.total_runs
	if Stats.best_floor > 1:
		info += "   ·   " + tr("Nejhlubší patro: %d") % Stats.best_floor
	if Stats.records.has("grade"):
		info += "   ·   " + tr("Nejlepší známka: %s") % Stats.GRADES[Stats.records["grade"]]
	_text(box, info, 6, Color(0.5, 0.55, 0.62))
	_text(box, Controls.hint(), 6, Color(0.5, 0.55, 0.62))
	_footer(tr("Prototyp") + " v1.0  ·  4ITE PHR  ·  Jakub Steinz (Coffee2028)")
	play.grab_focus()


func show_pause(player: Node = null) -> void:
	if player:
		_player = player
	player = _player
	var box := _new_screen(Color(0.02, 0.02, 0.04, 0.82))
	_text(box, "PAUZA", 20, TURQUOISE)
	_text(box, "%s   ·   %s   ·   %s   ·   %s" % [tr("Pokus #%d") % Stats.run_number,
		Stats.format_time(Stats.run_seconds()), tr("patro %d") % Stats.floor_reached,
		tr("Šrouby: %d") % player.screws], 6, Color(0.6, 0.65, 0.72))
	# ikony všech předmětů, které robot má
	var icons := HFlowContainer.new()
	icons.alignment = FlowContainer.ALIGNMENT_CENTER
	icons.custom_minimum_size = Vector2(0, 16)
	for id in player.items:
		var icon := TextureRect.new()
		icon.texture = Items.ALL[id]["icon"]
		icon.tooltip_text = tr(Items.ALL[id]["name"])
		icons.add_child(icon)
	box.add_child(icons)
	_spacer(box, 4)
	var resume := _button(box, "POKRAČOVAT", resume_pressed)
	_button(box, "NOVÝ POKUS", restart_pressed)
	_button(box, "NASTAVENÍ", Signal()).pressed.connect(_open_settings.bind(show_pause))
	var stats_btn := _button(box, "SLOŽKA SE STATISTIKAMI", Signal())
	stats_btn.pressed.connect(Stats.open_folder)
	_button(box, "HLAVNÍ MENU", menu_pressed)
	_spacer(box, 4)
	_text(box, Controls.hint(), 6, Color(0.5, 0.55, 0.62))
	resume.grab_focus()


func show_game_over() -> void:
	var run: Dictionary = Stats.last_run
	var box := _new_screen(Color(0.06, 0.02, 0.02, 0.88))
	box.add_theme_constant_override("separation", 2)
	_text(box, "ROBOT ZNIČEN", 16, ORANGE)
	_text(box, "%s   ·   %s   ·   %s   ·   %s" % [tr("Pokus #%d") % Stats.run_number,
		tr("čas %s") % Stats.format_time(run["seconds"]), tr("vyčištěno místností: %d") % Stats.rooms_cleared,
		tr("poražení bossové: %d") % Stats.run_boss_kills], 6, Color(0.75, 0.75, 0.8))
	_spacer(box, 2)
	# tabulka: co, kolik, známka, případně „REKORD!“ – řádky se ukazují postupně
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 18)
	box.add_child(row)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 0)
	row.add_child(grid)
	var v: Dictionary = run["values"]
	var shown := [
		["floor", "Patro", str(v["floor"])],
		["kills", "Zničeno nepřátel", str(v["kills"])],
		["damage", "Poškození", "%d" % v["damage"]],
		["dps", "Nejvyšší DPS", "%.1f" % v["dps"]],
		["accuracy", "Přesnost", "%d %%" % v["accuracy"]],
	]
	var reveal: Array[Array] = []
	for r in shown:
		var cells: Array = [
			_cell(grid, r[1], 7, Color(0.8, 0.82, 0.88)),
			_cell(grid, r[2], 7, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT),
			_cell(grid, Stats.GRADES[run["grades"][r[0]]], 8, _grade_color(run["grades"][r[0]])),
			_cell(grid, "REKORD!" if r[0] in run["new_records"] else "", 5, GOLD),
		]
		reveal.append(cells)
	# celková známka vpravo, velká
	var overall_box := VBoxContainer.new()
	overall_box.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(overall_box)
	_text(overall_box, "ZNÁMKA", 6, Color(0.7, 0.72, 0.78))
	var big := _text(overall_box, Stats.GRADES[run["overall"]], 28, _grade_color(run["overall"]))
	var big_record := _text(overall_box, "NEJLEPŠÍ!" if "grade" in run["new_records"] else "", 5, GOLD)
	reveal.append([big, big_record])
	for cells in reveal:
		for c in cells:
			c.modulate.a = 0.0
	if not Stats.items_taken.is_empty():
		var counts := {}                  # „Optická čočka ×6“ místo šesti stejných jmen
		for n in Stats.items_taken:
			counts[n] = counts.get(n, 0) + 1
		var names := []
		for n in counts:
			names.append(tr(n) + (" ×%d" % counts[n] if counts[n] > 1 else ""))
		var l := _text(box, tr("Předměty: ") + ", ".join(names), 6, Color(0.6, 0.65, 0.72))
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # s hodně předměty by se nevešly
	if not unlocks.is_empty():                # Garáž: co hráč v tomhle pokusu odemkl
		var names := []
		for a in unlocks:
			names.append(tr(GARAGE.part_name(a["unlock"][0], a["unlock"][1])))
		_text(box, tr("Odemčeno v Garáži: %s") % ", ".join(names), 7, GOLD)
		unlocks = []
	_spacer(box, 4)
	var again := _button(box, "ZNOVU", restart_pressed)
	_button(box, "HLAVNÍ MENU", menu_pressed)
	_text(box, tr("%s: rychlý restart") % Controls.key_name("restart"), 6, Color(0.5, 0.55, 0.62))
	_delay_focus(box, again)
	_reveal(reveal, not run["new_records"].is_empty())


## Postupné odhalení řádků se známkami (pro radost): cink, cink, cink … a nakonec velká známka.
func _reveal(rows: Array[Array], record: bool) -> void:
	var tw := screen.create_tween()
	for i in rows.size():
		var last := i == rows.size() - 1
		tw.tween_interval(0.5 if last else 0.22)
		for c in rows[i]:
			tw.parallel().tween_property(c, "modulate:a", 1.0, 0.12)
		if last:
			var big: Label = rows[i][0]
			tw.tween_callback(func():
				big.pivot_offset = big.size / 2.0
				big.scale = Vector2(2.2, 2.2)
				big.create_tween().tween_property(big, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK)
				Sfx.play("record" if record else "item"))
		else:
			tw.tween_callback(Sfx.play.bind("grade", -4.0, 0.0))


func _cell(grid: Control, text: String, size: int, color: Color,
		align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = align
	l.label_settings = Fx.small_text(color, size)
	grid.add_child(l)
	return l


func _grade_color(g: int) -> Color:
	return [Color(0.55, 0.57, 0.62), ORANGE, Color(0.45, 0.88, 0.4), TURQUOISE, GOLD][g]


## ---------- garáž ----------

## Vzhled robota: vlevo náhled a tlačítka (každé zmáčknutí = další odemčená možnost),
## vpravo seznam úspěchů a co za ně je.
func show_garage(focus := 0) -> void:
	var box := _new_screen(Color(0.03, 0.035, 0.05, 0.96))
	_back = show_title
	_text(box, "GARÁŽ", 12, GOLD)
	_text(box, "Za úspěchy odemkneš nový vzhled robota (jen vzhled, ne sílu).", 6, Color(0.6, 0.65, 0.72))
	_spacer(box, 2)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	box.add_child(row)
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 2)
	row.add_child(left)
	# náhled: robot 3× zvětšený, s čepicí
	var preview := TextureRect.new()
	preview.custom_minimum_size = Vector2(48, 48)
	preview.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	preview.stretch_mode = TextureRect.STRETCH_SCALE
	preview.texture = _frame(GARAGE.texture(_garage_who), 0)
	left.add_child(preview)
	var look := GARAGE.look(_garage_who)
	if look["hat"] != "":
		var hat := TextureRect.new()
		hat.texture = _frame(GARAGE.HATS, GARAGE.HAT_FRAMES[look["hat"]])
		hat.stretch_mode = TextureRect.STRETCH_SCALE
		hat.set_anchors_preset(Control.PRESET_FULL_RECT)
		preview.add_child(hat)
	var buttons: Array[Button] = []
	var who := _button(left, tr("HRÁČ %d") % (_garage_who + 1), Signal())
	who.pressed.connect(func():
		_garage_who = 1 - _garage_who
		show_garage(0))
	buttons.append(who)
	for part in GARAGE.PARTS:
		var b := _button(left, "%s: %s" % [tr(GARAGE.PARTS[part][0]), tr(GARAGE.part_name(part, look[part]))], Signal())
		b.pressed.connect(_next_look.bind(part, buttons.size()))
		buttons.append(b)
	# úspěchy
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 1)
	row.add_child(list)
	_cell(list, tr("ÚSPĚCHY  %d / %d") % [Stats.unlocked.size(), GARAGE.ACHIEVEMENTS.size()], 7, GOLD)
	for a in GARAGE.ACHIEVEMENTS:
		var done: bool = a["id"] in Stats.unlocked
		var reward := tr(GARAGE.part_name(a["unlock"][0], a["unlock"][1]))
		var count := "" if done or a["goal"] <= 1 else "  (%d/%d)" % [mini(GARAGE.progress(a["id"]), a["goal"]), a["goal"]]
		_cell(list, "%s%s" % [tr(a["text"]), count], 6, Color.WHITE if done else Color(0.55, 0.58, 0.65))
		_cell(list, "   → " + reward, 6, GOLD if done else Color(0.4, 0.42, 0.48))
	_spacer(box, 4)
	var back := _button(box, "ZPĚT", Signal())
	back.pressed.connect(show_title)
	buttons.append(back)
	buttons[clampi(focus, 0, buttons.size() - 1)].grab_focus()


## Další odemčená možnost téhle části vzhledu (zamčené se přeskočí).
func _next_look(part: String, button: int) -> void:
	var options: Array = GARAGE.PARTS[part][1]
	var current: String = GARAGE.look(_garage_who)[part]
	var i := options.find(options.filter(func(o): return o[0] == current)[0])
	for step in options.size():
		i = (i + 1) % options.size()
		if GARAGE.is_unlocked(part, options[i][0]):
			break
	Stats.looks[_garage_who][part] = options[i][0]
	Stats.save()
	show_garage(button)


## Jeden snímek 16×16 z obrázku s více snímky vedle sebe.
func _frame(tex: Texture2D, index: int) -> AtlasTexture:
	var a := AtlasTexture.new()
	a.atlas = tex
	a.region = Rect2(index * 16, 0, 16, 16)
	return a


## ---------- rekordy ----------

func show_records() -> void:
	var box := _new_screen(Color(0.03, 0.035, 0.05, 0.96))
	_back = show_title
	_text(box, "REKORDY", 12, GOLD)
	_spacer(box, 2)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 30)
	box.add_child(row)
	var r := Stats.records
	var best := _record_column(row, "NEJLEPŠÍ POKUS")
	_record_row(best, "Nejhlubší patro", str(Stats.best_floor) if Stats.best_floor > 0 else "–")
	_record_row(best, "Zničeno nepřátel", str(r["kills"]) if r.has("kills") else "–")
	_record_row(best, "Poškození", "%d" % r["damage"] if r.has("damage") else "–")
	_record_row(best, "Nejvyšší DPS", "%.1f" % r["dps"] if r.has("dps") else "–")
	_record_row(best, "Přesnost", "%d %%" % r["accuracy"] if r.has("accuracy") else "–")
	_record_row(best, "Nejdelší pokus", Stats.format_time(r["seconds"]) if r.has("seconds") else "–")
	_record_row(best, "Nejlepší známka", Stats.GRADES[r["grade"]] if r.has("grade") else "–",
		_grade_color(r.get("grade", 0)) if r.has("grade") else Color.WHITE)
	var t := Stats.totals
	var all := _record_column(row, "CELKEM")
	_record_row(all, "Pokusy", str(Stats.total_runs))
	_record_row(all, "Zničeno nepřátel", str(t.get("kills", 0)))
	_record_row(all, "Poškození", "%d" % t.get("damage", 0.0))
	_record_row(all, "Poražení bossové", str(Stats.boss_kills))
	# tajný boss: dokud ho hráč neporazí, jen otazníky
	_record_row(all, "Tajný boss", str(Stats.secret_boss_kills) if Stats.secret_boss_kills > 0 else "???",
		GOLD if Stats.secret_boss_kills > 0 else Color(0.5, 0.55, 0.62))
	_record_row(all, "Čas ve hře", _long_time(t.get("seconds", 0)))
	_spacer(box, 6)
	var back := _button(box, "ZPĚT", Signal())
	back.pressed.connect(show_title)
	back.grab_focus()


func _record_column(row: Control, title: String) -> GridContainer:
	var col := VBoxContainer.new()
	row.add_child(col)
	_text(col, title, 7, TURQUOISE)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 0)
	col.add_child(grid)
	return grid


func _record_row(grid: Control, label: String, value: String, color := Color.WHITE) -> void:
	_cell(grid, label, 7, Color(0.75, 0.78, 0.85))
	_cell(grid, value, 7, color, HORIZONTAL_ALIGNMENT_RIGHT)


## Čas ve hře: „12:05“ nebo s hodinami „1:02:05“.
func _long_time(seconds: int) -> String:
	if seconds < 3600:
		return Stats.format_time(seconds)
	return "%d:%02d:%02d" % [seconds / 3600, seconds / 60 % 60, seconds % 60]


## ---------- nastavení ----------

func _open_settings(back: Callable) -> void:
	_settings_back = back
	show_settings()


## focus = který řádek má mít po překreslení výběr (při změně se obrazovka postaví znovu,
## aby se hned ukázala nová hodnota i nový jazyk)
func show_settings(focus := 0) -> void:
	var box := _new_screen(Color(0.03, 0.035, 0.05, 0.94))
	box.add_theme_constant_override("separation", 1)     # 10 řádků se musí vejít na výšku
	_back = _settings_back
	_text(box, "NASTAVENÍ", 12, TURQUOISE)
	var rows: Array[Control] = []
	rows.append(_setting(box, rows.size(), "JAZYK", "ČEŠTINA" if Settings.language == "cs" else "ENGLISH",
		func(): Settings.set_value("language", "en" if Settings.language == "cs" else "cs")))
	rows.append(_volume_row(box, "volume", "HLASITOST"))
	rows.append(_volume_row(box, "music", "HUDBA"))
	rows.append(_setting(box, rows.size(), "CELÁ OBRAZOVKA", _on_off(Settings.fullscreen),
		func(): Settings.set_value("fullscreen", not Settings.fullscreen)))
	rows.append(_setting(box, rows.size(), "VELIKOST OKNA", "%d×" % Settings.window_scale,
		func(): Settings.set_value("window_scale", 2 + (Settings.window_scale - 1) % 3)))   # 2 → 3 → 4 → 2
	rows.append(_setting(box, rows.size(), "OTŘESY OBRAZOVKY", _on_off(Settings.shake),
		func(): Settings.set_value("shake", not Settings.shake)))
	rows.append(_setting(box, rows.size(), "VOLNÉ MÍŘENÍ (OVLADAČ)", _on_off(Settings.free_aim),
		func(): Settings.set_value("free_aim", not Settings.free_aim)))
	rows.append(_setting(box, rows.size(), "VIBRACE (OVLADAČ)", _on_off(Settings.vibration),
		func(): Settings.set_value("vibration", not Settings.vibration)))
	rows.append(_setting(box, rows.size(), "ROZLOŽENÍ OVLADAČE", "ISAAC" if Settings.pad_layout == "isaac" else "PÁČKY",
		func():
			Settings.set_value("pad_layout", "sticks" if Settings.pad_layout == "isaac" else "isaac")
			Controls.rebuild()))
	var pair := HBoxContainer.new()                     # dvě tlačítka vedle sebe, ať se vše vejde
	pair.alignment = BoxContainer.ALIGNMENT_CENTER
	pair.add_theme_constant_override("separation", 4)
	box.add_child(pair)
	var controls := _button(pair, "OVLÁDÁNÍ", Signal())
	controls.custom_minimum_size.x = 93
	controls.pressed.connect(show_controls)
	rows.append(controls)
	var back := _button(pair, "ZPĚT", Signal())
	back.custom_minimum_size.x = 93
	back.pressed.connect(func(): _back.call())
	rows.append(back)
	rows[clampi(focus, 0, rows.size() - 1)].grab_focus()


func _on_off(value: bool) -> String:
	return "ZAP" if value else "VYP"


## Tlačítko „NÁZEV: HODNOTA“. Po stisku změní nastavení a obrazovku překreslí.
func _setting(box: Control, index: int, label: String, value: String, change: Callable) -> Button:
	var b := _button(box, tr(label) + ": " + tr(value), Signal())
	b.custom_minimum_size.x = 190
	b.pressed.connect(func():
		change.call()
		show_settings(index))
	return b


## Hlasitost: posuvník (šipky / D-pad doleva a doprava, nebo myš).
## Řádek s posuvníkem hlasitosti (key = "volume" nebo "music").
func _volume_row(box: Control, key: String, title: String) -> Control:
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var label := Label.new()
	label.custom_minimum_size = Vector2(96, 0)
	label.label_settings = Fx.small_text(Color(0.85, 0.88, 0.93))
	label.text = "%s: %d %%" % [tr(title), roundi(Settings.get(key) * 100)]
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.1
	slider.value = Settings.get(key)
	slider.custom_minimum_size = Vector2(90, 14)
	slider.value_changed.connect(func(v: float):
		Settings.set_value(key, v)
		label.text = "%s: %d %%" % [tr(title), roundi(v * 100)]
		Sfx.play("blip"))
	row.add_child(label)
	row.add_child(slider)
	box.add_child(row)
	return slider


## ---------- ovládání (přemapování) ----------

func show_controls(focus := 0) -> void:
	var box := _new_screen(Color(0.03, 0.035, 0.05, 0.94))
	_back = show_settings.bind(9)          # zpátky na řádek OVLÁDÁNÍ (desátý řádek nastavení)
	_text(box, "OVLÁDÁNÍ", 10, TURQUOISE)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 0)
	box.add_child(grid)
	for head in ["", "Klávesnice", "Ovladač"]:
		var h := Label.new()
		h.text = head
		h.label_settings = Fx.small_text(Color(0.5, 0.55, 0.62), 6)
		h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		grid.add_child(h)
	var buttons: Array[Button] = []
	for action in Controls.LABELS:
		var lbl := Label.new()
		lbl.text = Controls.LABELS[action]
		lbl.label_settings = Fx.small_text(Color(0.85, 0.88, 0.93), 6)
		lbl.custom_minimum_size = Vector2(80, 0)
		grid.add_child(lbl)
		for pad in [false, true]:
			var b := Button.new()
			b.theme_type_variation = "SmallButton"
			b.custom_minimum_size = Vector2(60, 0)
			var waiting: bool = _waiting.get("action") == action and _waiting.get("pad") == pad
			b.text = "stiskni…" if waiting else Controls.key_name(action, pad)
			b.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_ALWAYS if waiting else Node.AUTO_TRANSLATE_MODE_DISABLED
			var index := buttons.size()
			b.pressed.connect(func():
				Sfx.play("blip")
				_waiting = {"action": action, "pad": pad, "since": Time.get_ticks_msec(), "focus": index}
				show_controls(index))
			b.focus_entered.connect(func(): Sfx.play("blip", -10.0, 0.0))
			grid.add_child(b)
			buttons.append(b)
	var reset := _button(box, "VÝCHOZÍ OVLÁDÁNÍ", Signal())
	reset.pressed.connect(func():
		Settings.reset_bindings()
		show_controls(buttons.size()))
	buttons.append(reset)
	buttons.append(_button(box, "ZPĚT", Signal()))
	buttons[-1].pressed.connect(func(): _back.call())
	buttons[clampi(focus, 0, buttons.size() - 1)].grab_focus()


# ---------- pomocné funkce ----------

func _new_screen(bg: Color) -> VBoxContainer:
	hide_all()
	_back = Callable()
	screen = Control.new()
	screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.theme = theme_res
	add_child(screen)
	var back := MENU_BG.new()
	back.bg = bg
	back.full = bg.a >= 1.0          # neprůhledné pozadí = úvodní obrazovka s celou továrnou
	screen.add_child(back)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 3)
	screen.add_child(box)
	screen.modulate.a = 0.0
	screen.create_tween().tween_property(screen, "modulate:a", 1.0, 0.2)
	return box


func _text(box: Control, text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.label_settings = Fx.small_text(color, size)
	box.add_child(l)
	return l


func _spacer(box: Control, height: float) -> void:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, height)
	box.add_child(c)


func _button(box: Control, text: String, sig: Signal) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(120, 16)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	if not sig.is_null():
		b.pressed.connect(func(): sig.emit())
	b.pressed.connect(func(): Sfx.play("clunk"))
	b.focus_entered.connect(func(): Sfx.play("blip", -10.0, 0.0))
	box.add_child(b)
	return b


func _footer(text: String) -> void:
	var l := Label.new()
	l.text = text
	l.label_settings = Fx.small_text(Color(0.35, 0.38, 0.45), 6)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = Vector2(0, 204)
	l.size = Vector2(384, 10)
	screen.add_child(l)


## Po zničení robota chvíli počká, než jde tlačítko zmáčknout
## (aby hráč, který právě drží „střelbu dolů“ = A, omylem hned nezačal znovu).
func _delay_focus(box: Control, button: Button) -> void:
	for c in box.get_children():
		if c is Button:
			c.disabled = true
	await get_tree().create_timer(0.8, true, false, true).timeout
	if not is_instance_valid(button):
		return
	for c in box.get_children():
		if c is Button:
			c.disabled = false
	button.grab_focus()


func _make_theme() -> Theme:
	var t := Theme.new()
	t.default_font_size = 8
	# tlačítka = nýtované plechy; zmáčknuté se zamáčkne dolů (i s nápisem)
	var normal := _plate(0, 2, 4)
	var focus := _plate(1, 2, 4)
	var pressed := _plate(2, 4, 2)
	for state in ["normal", "disabled"]:
		t.set_stylebox(state, "Button", normal)
	t.set_stylebox("hover", "Button", focus)
	t.set_stylebox("focus", "Button", focus)
	t.set_stylebox("pressed", "Button", pressed)
	t.set_color("font_color", "Button", Color(0.85, 0.88, 0.93))
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_focus_color", "Button", Color.WHITE)
	t.set_color("font_pressed_color", "Button", Color.WHITE)
	t.set_color("font_disabled_color", "Button", Color(0.45, 0.48, 0.55))
	# malá tlačítka na obrazovce Ovládání (menší písmo a okraje, ať se vejde 11 řádků)
	t.set_type_variation("SmallButton", "Button")
	t.set_font_size("font_size", "SmallButton", 6)
	for state in ["normal", "disabled", "hover", "focus", "pressed"]:
		var small: StyleBoxTexture = t.get_stylebox(state, "Button").duplicate()
		small.content_margin_top = 1 if state == "pressed" else 0      # nápis o 1 px níž, když je zmáčknuté
		small.content_margin_bottom = 1 if state == "pressed" else 2
		t.set_stylebox(state, "SmallButton", small)
	# posuvníky hlasitosti: tmavá drážka v plechu, tyrkysová náplň, ocelová páčka
	var slot := StyleBoxFlat.new()
	slot.bg_color = Color(0.04, 0.04, 0.06)
	slot.border_color = Color(0.25, 0.27, 0.32)
	slot.set_border_width_all(1)
	slot.content_margin_top = 3
	slot.content_margin_bottom = 3
	var fill := slot.duplicate()
	fill.bg_color = Color(0.06, 0.56, 0.53)
	var fill_lit := slot.duplicate()
	fill_lit.bg_color = TURQUOISE
	t.set_stylebox("slider", "HSlider", slot)
	t.set_stylebox("grabber_area", "HSlider", fill)
	t.set_stylebox("grabber_area_highlight", "HSlider", fill_lit)
	t.set_icon("grabber", "HSlider", _knob(Color(0.42, 0.45, 0.5)))
	t.set_icon("grabber_highlight", "HSlider", _knob(TURQUOISE))
	return t


## Páčka posuvníku 6 × 10 px: ocelový hranolek s rýhou uprostřed.
func _knob(stripe: Color) -> ImageTexture:
	var img := Image.create(6, 10, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.08, 0.06, 0.09))
	img.fill_rect(Rect2i(1, 1, 4, 8), Color(0.65, 0.68, 0.72))
	img.fill_rect(Rect2i(1, 7, 4, 2), Color(0.42, 0.45, 0.5))
	img.fill_rect(Rect2i(2, 3, 2, 3), stripe)
	return ImageTexture.create_from_image(img)


## Plech tlačítka ze 3 obrázků vedle sebe (ui_button.png). Okraje 4 px se neroztahují (nýty zůstanou
## v rozích). top / bottom = místo nad a pod nápisem; zmáčknutý plech je o 2 px níž, tak i nápis.
func _plate(frame: int, top: int, bottom: int) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = T_BUTTON
	s.region_rect = Rect2(frame * 16, 0, 16, 16)
	s.texture_margin_left = 4
	s.texture_margin_right = 4
	s.texture_margin_top = 5 if frame == 2 else 3
	s.texture_margin_bottom = 2 if frame == 2 else 4
	s.content_margin_left = 6
	s.content_margin_right = 6
	s.content_margin_top = top
	s.content_margin_bottom = bottom
	return s
