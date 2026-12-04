extends Node
## Statistiky pro ověření hypotéz z ideového plánu:
##   H1: kolik pokusů hráč odehraje za jedno spuštění hry (cíl: v průměru aspoň 3),
##   H2: ve kterém pokusu poprvé porazí bosse prvního patra (cíl: nejpozději ve 3.).
## Patra jdou donekonečna, takže pokus končí jen zničením robota nebo vzdáním.
## Souhrn se ukládá do user://stats.cfg, každý pokus jako řádek do user://pokusy.csv
## (na Windows: %APPDATA%\SCRAPBOT\). CSV jde otevřít v Excelu.

const CFG_PATH := "user://stats.cfg"
const CSV_PATH := "user://pokusy.csv"
const HEADER := "datum;pokus;pokus_od_spusteni;vysledek;vycistene_mistnosti;dosel_k_bossovi;cas_s;predmety;patro;porazeni_bossove"

var total_runs := 0            # všechny pokusy na tomhle počítači
var session_runs := 0          # pokusy od spuštění hry
var boss_kills := 0
var first_boss_kill_run := 0   # ve kterém pokusu padl boss poprvé (0 = zatím nikdy)
var best_floor := 0            # nejhlubší patro, kam se kdy robot dostal

# právě probíhající pokus
var run_active := false
var run_number := 0
var run_start_ms := 0
var rooms_cleared := 0
var reached_boss := false
var floor_reached := 1
var run_boss_kills := 0
var items_taken: Array[String] = []


func _ready() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(CFG_PATH) == OK:
		total_runs = cfg.get_value("stats", "total_runs", 0)
		boss_kills = cfg.get_value("stats", "boss_kills", 0)
		first_boss_kill_run = cfg.get_value("stats", "first_boss_kill_run", 0)
		best_floor = cfg.get_value("stats", "best_floor", 0)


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
	run_active = true
	_save()


## Boss poražen (pokus tím nekončí, robot jde do dalšího patra).
func boss_defeated() -> void:
	boss_kills += 1
	run_boss_kills += 1
	if first_boss_kill_run == 0:
		first_boss_kill_run = run_number
	_save()


func next_floor() -> void:
	floor_reached += 1
	best_floor = maxi(best_floor, floor_reached)
	_save()


## result: "smrt" nebo "vzdal" (nový pokus / návrat do menu uprostřed hry / zavření okna)
func end_run(result: String) -> void:
	if not run_active:
		return
	run_active = false
	best_floor = maxi(best_floor, floor_reached)
	_save()
	_append_csv(result)


func run_seconds() -> float:
	return (Time.get_ticks_msec() - run_start_ms) / 1000.0


func format_time(seconds: float) -> String:
	var s := int(seconds)
	return "%d:%02d" % [s / 60, s % 60]


func open_folder() -> void:
	OS.shell_open(ProjectSettings.globalize_path("user://"))


func _save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("stats", "total_runs", total_runs)
	cfg.set_value("stats", "boss_kills", boss_kills)
	cfg.set_value("stats", "first_boss_kill_run", first_boss_kill_run)
	cfg.set_value("stats", "best_floor", best_floor)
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
	]
	f.store_line(";".join(row))
	f.close()


## CSV z verze 0.1 má méně sloupců: přejmenuje se na pokusy_v01.csv a začne se nový soubor,
## aby se v Excelu nepomíchaly sloupce.
func _keep_old_csv() -> void:
	if not FileAccess.file_exists(CSV_PATH):
		return
	var f := FileAccess.open(CSV_PATH, FileAccess.READ)
	var header := f.get_line() if f else HEADER
	if f:
		f.close()
	if header != HEADER:
		DirAccess.rename_absolute(CSV_PATH, "user://pokusy_v01.csv")
