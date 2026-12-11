extends Node
## Statistiky pro ověření hypotéz z ideového plánu:
##   H1: kolik pokusů hráč odehraje za jedno spuštění hry (cíl: v průměru aspoň 3),
##   H2: ve kterém pokusu poprvé porazí bosse prvního patra (cíl: nejpozději ve 3.).
## Patra jdou donekonečna, takže pokus končí jen zničením robota nebo vzdáním.
## Navíc počítá výkon v pokusu (zničení nepřátelé, poškození, nejvyšší DPS, přesnost),
## dává za něj známky S/A/B/C/D a hlídá rekordy.
## Souhrn se ukládá do user://stats.cfg, každý pokus jako řádek do user://pokusy.csv
## (na Windows: %APPDATA%\SCRAPBOT\). CSV jde otevřít v Excelu.

const CFG_PATH := "user://stats.cfg"
const CSV_PATH := "user://pokusy.csv"
const HEADER := "datum;pokus;pokus_od_spusteni;vysledek;vycistene_mistnosti;dosel_k_bossovi;cas_s;predmety;patro;porazeni_bossove;zniceno;poskozeni;max_dps;presnost_pct;znamka"
const GRADES := ["D", "C", "B", "A", "S"]
# hranice známek: od kolika je C, B, A, S (pod první hranicí je D)
const LIMITS := {
	"floor": [2, 3, 5, 7],
	"kills": [15, 35, 70, 120],
	"damage": [40, 120, 300, 600],
	"dps": [3.5, 5.0, 8.0, 12.0],
	"accuracy": [25, 35, 45, 60],          # střely letí přes celou místnost, 100 % je nereálné
}
const DPS_WINDOW_MS := 2000      # DPS = poškození za poslední 2 sekundy / 2

var total_runs := 0            # všechny pokusy na tomhle počítači
var session_runs := 0          # pokusy od spuštění hry
var boss_kills := 0
var secret_boss_kills := 0     # tajný boss PROTOTYP (verze 0.9)
# verze 1.0 – Garáž (garage.gd): úspěchy a vzhled robota
var secrets_found := 0         # odhalené tajné místnosti (celkem)
var coop_boss_kills := 0       # bossové poražení ve hře ve dvou
var unlocked: Array = []       # splněné úspěchy (id z garage.gd)
var looks: Array = [{}, {}]    # vybraný vzhled 1. a 2. hráče: {"color", "metal", "hat", "trail"}
var first_boss_kill_run := 0   # ve kterém pokusu padl boss poprvé (0 = zatím nikdy)
var best_floor := 0            # nejhlubší patro, kam se kdy robot dostal
var records := {}              # nejlepší výsledky: {"kills": 80, "dps": 9.5, "grade": 3, …}
var totals := {}               # součty za všechny pokusy: {"kills", "damage", "seconds"}
var last_run := {}             # souhrn posledního pokusu pro obrazovku konce (viz _summary)

# právě probíhající pokus
var run_active := false
var run_number := 0
var run_start_ms := 0
var rooms_cleared := 0
var reached_boss := false
var floor_reached := 1
var run_boss_kills := 0
var items_taken: Array[String] = []
var kills := 0
var damage := 0.0
var max_dps := 0.0
var shots := 0                 # výstřely robota (počítá bullet.gd)
var hits := 0                  # z toho zásahy nepřátel
var _recent: Array = []        # [čas_ms, poškození] za poslední 2 s (pro DPS)


func _ready() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(CFG_PATH) == OK:
		total_runs = cfg.get_value("stats", "total_runs", 0)
		boss_kills = cfg.get_value("stats", "boss_kills", 0)
		secret_boss_kills = cfg.get_value("stats", "secret_boss_kills", 0)
		secrets_found = cfg.get_value("stats", "secrets_found", 0)
		coop_boss_kills = cfg.get_value("stats", "coop_boss_kills", 0)
		unlocked = cfg.get_value("garage", "unlocked", [])
		looks = cfg.get_value("garage", "looks", [{}, {}])
		first_boss_kill_run = cfg.get_value("stats", "first_boss_kill_run", 0)
		best_floor = cfg.get_value("stats", "best_floor", 0)
		records = cfg.get_value("stats", "records", {})
		totals = cfg.get_value("stats", "totals", {})


func start_run() -> void:
	total_runs += 1
	session_runs += 1
	run_number = total_runs
	run_start_ms = Time.get_ticks_msec()
	rooms_cleared = 0
	reached_boss = false
	floor_reached = 1
	run_boss_kills = 0
	items_taken.clear()
	kills = 0
	damage = 0.0
	max_dps = 0.0
	shots = 0
	hits = 0
	_recent.clear()
	last_run = {}
	run_active = true
	_save()


## Boss poražen (pokus tím nekončí, robot jde do dalšího patra).
func boss_defeated() -> void:
	boss_kills += 1
	run_boss_kills += 1
	if first_boss_kill_run == 0:
		first_boss_kill_run = run_number
	_save()


func secret_boss_defeated() -> void:
	secret_boss_kills += 1
	_save()


func next_floor() -> void:
	floor_reached += 1
	best_floor = maxi(best_floor, floor_reached)
	_save()


func add_kill() -> void:
	if run_active:
		kills += 1


## Poškození, které robot způsobil (střely, EMP, pancíř). Hlídá i nejvyšší DPS.
func add_damage(amount: float) -> void:
	if not run_active or amount <= 0.0:
		return
	damage += amount
	_recent.append([Time.get_ticks_msec(), amount])
	max_dps = maxf(max_dps, dps())


## Poškození za sekundu za poslední 2 sekundy.
func dps() -> float:
	var now := Time.get_ticks_msec()
	while not _recent.is_empty() and now - _recent[0][0] > DPS_WINDOW_MS:
		_recent.pop_front()
	var sum := 0.0
	for r in _recent:
		sum += r[1]
	return sum / (DPS_WINDOW_MS / 1000.0)


## Přesnost v procentech (kolik střel trefilo nepřítele).
func accuracy() -> float:
	return 100.0 * hits / shots if shots > 0 else 0.0


## Známka za jednu hodnotu: 0 = D … 4 = S.
static func grade(key: String, value: float) -> int:
	var g := 0
	for limit in LIMITS[key]:
		if value >= limit:
			g += 1
	return g


## result: "smrt" nebo "vzdal" (nový pokus / návrat do menu uprostřed hry / zavření okna)
func end_run(result: String) -> void:
	if not run_active:
		return
	run_active = false
	best_floor = maxi(best_floor, floor_reached)
	last_run = _summary()
	_update_records()
	_save()
	_append_csv(result)


## Souhrn pokusu: hodnoty, známky, celková známka a které rekordy padly.
func _summary() -> Dictionary:
	var values := {
		"floor": floor_reached,
		"kills": kills,
		"damage": snappedf(damage, 0.1),
		"dps": snappedf(max_dps, 0.1),
		"accuracy": roundf(accuracy()),
	}
	var grades := {}
	var sum := 0
	for key in values:
		grades[key] = grade(key, values[key])
		sum += grades[key]
	return {
		"values": values,
		"grades": grades,
		"overall": roundi(float(sum) / values.size()),
		"seconds": int(run_seconds()),
		"new_records": [],
	}


func _update_records() -> void:
	var v: Dictionary = last_run["values"]
	var candidates := v.duplicate()
	candidates["grade"] = last_run["overall"]
	candidates["seconds"] = last_run["seconds"]
	if shots < 30:
		candidates.erase("accuracy")      # pár šťastných výstřelů se nepočítá
	for key in candidates:
		if candidates[key] > records.get(key, 0):
			# první pokus vůbec nehlásí „nový rekord“ u všeho najednou
			if records.has(key):
				last_run["new_records"].append(key)
			records[key] = candidates[key]
	totals["kills"] = totals.get("kills", 0) + kills
	totals["damage"] = totals.get("damage", 0.0) + damage
	totals["seconds"] = totals.get("seconds", 0) + last_run["seconds"]


func run_seconds() -> float:
	return (Time.get_ticks_msec() - run_start_ms) / 1000.0


func format_time(seconds: float) -> String:
	var s := int(seconds)
	return "%d:%02d" % [s / 60, s % 60]


func open_folder() -> void:
	OS.shell_open(ProjectSettings.globalize_path("user://"))


## Uložení zvenku (Garáž).
func save() -> void:
	_save()


func _save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("stats", "total_runs", total_runs)
	cfg.set_value("stats", "boss_kills", boss_kills)
	cfg.set_value("stats", "secret_boss_kills", secret_boss_kills)
	cfg.set_value("stats", "secrets_found", secrets_found)
	cfg.set_value("stats", "coop_boss_kills", coop_boss_kills)
	cfg.set_value("garage", "unlocked", unlocked)
	cfg.set_value("garage", "looks", looks)
	cfg.set_value("stats", "first_boss_kill_run", first_boss_kill_run)
	cfg.set_value("stats", "best_floor", best_floor)
	cfg.set_value("stats", "records", records)
	cfg.set_value("stats", "totals", totals)
	cfg.save(CFG_PATH)


func _append_csv(result: String) -> void:
	_keep_old_csv()
	var is_new := not FileAccess.file_exists(CSV_PATH)
	var f := FileAccess.open(CSV_PATH, FileAccess.READ_WRITE if not is_new else FileAccess.WRITE)
	if f == null:
		return
	f.seek_end()
	if is_new:
		f.store_line(HEADER)
	var row := [
		Time.get_datetime_string_from_system(false, true),
		str(run_number),
		str(session_runs),
		result,
		str(rooms_cleared),
		"ano" if reached_boss else "ne",
		str(int(run_seconds())),
		", ".join(items_taken),
		str(floor_reached),
		str(run_boss_kills),
		str(kills),
		str(snappedf(damage, 0.1)),
		str(snappedf(max_dps, 0.1)),
		str(roundi(accuracy())),
		GRADES[last_run.get("overall", 0)],
	]
	f.store_line(";".join(row))
	f.close()


## CSV ze starší verze má jiné sloupce: přejmenuje se na pokusy_v01.csv (pak v02, v03 …)
## a začne se nový soubor, aby se v Excelu nepomíchaly sloupce.
func _keep_old_csv() -> void:
	if not FileAccess.file_exists(CSV_PATH):
		return
	var f := FileAccess.open(CSV_PATH, FileAccess.READ)
	var header := f.get_line() if f else HEADER
	if f:
		f.close()
	if header != HEADER:
		var n := 1
		while FileAccess.file_exists("user://pokusy_v%02d.csv" % n):
			n += 1
		DirAccess.rename_absolute(CSV_PATH, "user://pokusy_v%02d.csv" % n)
