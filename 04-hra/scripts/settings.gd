extends Node
## (autoload) Nastavení hry: jazyk, hlasitost, okno, otřesy, ovladač a přemapované ovládání.
## Ukládá se do user://settings.cfg (na Windows %APPDATA%\SCRAPBOT\), odděleně od statistik.

signal changed

const PATH := "user://settings.cfg"
const BASE_SIZE := Vector2i(384, 216)
const KEYS := ["language", "volume", "fullscreen", "window_scale", "shake", "free_aim", "vibration",
	"pad_layout", "bindings"]

var language := ""           # "cs" nebo "en" (prázdné = podle jazyka systému)
var volume := 0.8            # 0..1
var fullscreen := false
var window_scale := 3        # okno 2×, 3× nebo 4× větší než hra
var shake := true            # otřesy obrazovky
var free_aim := true         # ovladač: pravá páčka míří do všech stran, ne jen do 4
var vibration := true        # ovladač: zavibruje při zásahu
var pad_layout := "isaac"    # ovladač: "isaac" (střílí i Y/A/X/B) nebo "sticks" (střílí jen pravá páčka)
var bindings := {}           # přemapované ovládání: {"akce": {"keys": [...], "buttons": [...]}}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Lang.setup()
	var cfg := ConfigFile.new()
	if cfg.load(PATH) == OK:
		for key in KEYS:
			set(key, cfg.get_value("settings", key, get(key)))
	if language == "":
		language = "cs" if OS.get_locale_language() in ["cs", "sk"] else "en"
	apply()


## Změní jedno nastavení, použije ho a uloží.
func set_value(key: String, value) -> void:
	set(key, value)
	apply()
	save()


func apply() -> void:
	TranslationServer.set_locale(language)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(volume, 0.0001)))
	AudioServer.set_bus_mute(0, volume <= 0.0)
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		var size := BASE_SIZE * window_scale
		if DisplayServer.window_get_size() != size:
			DisplayServer.window_set_size(size)
			var screen := DisplayServer.window_get_current_screen()
			DisplayServer.window_set_position(DisplayServer.screen_get_position(screen)
				+ (DisplayServer.screen_get_size(screen) - size) / 2)
	changed.emit()


func save() -> void:
	var cfg := ConfigFile.new()
	for key in KEYS:
		cfg.set_value("settings", key, get(key))
	cfg.save(PATH)


## Přemapování: pad = false → nová klávesa, pad = true → nové tlačítko ovladače.
func set_binding(action: String, pad: bool, code: int) -> void:
	var b: Dictionary = bindings.get(action, {})
	b["buttons" if pad else "keys"] = [code]
	bindings[action] = b
	save()
	Controls.rebuild()


func reset_bindings() -> void:
	bindings = {}
	save()
	Controls.rebuild()
