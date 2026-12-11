class_name Boss
extends Enemy
## Společný základ všech bossů: velké tělo, skoro je nejde odhodit, pod polovinou
## životů se rozzuří. V dalším kole pater (tier 1 = MK.II, 2 = MK.III …) jsou rychlejší
## a střílí víc střel naráz.

var boss_name := "KLADIVO"
var tier := 0


func _init() -> void:
	spawn_time = 1.0


func _ready() -> void:
	tier = FloorTheme.tier(level)
	super._ready()
	radius = 12.0


func make_shape() -> Shape2D:
	var r := RectangleShape2D.new()
	r.size = Vector2(24, 24)
	return r


## Jméno pro horní lištu, např. „PEC MK.II“.
func title() -> String:
	return tr(boss_name) + FloorTheme.mark(level)


func angry() -> bool:
	return hp < max_hp * 0.5


## Násobek rychlosti útoků: rozzuřený boss a boss v dalším kole pater je rychlejší.
func pace() -> float:
	return (1.3 if angry() else 1.0) * (1.0 + 0.12 * tier)


## Kolik střel navíc přidat do salvy (každé kolo pater o dvě víc).
func extra() -> int:
	return 2 * tier


func hit(damage: float, from_dir := Vector2.ZERO, pierce := false, quiet := false) -> void:
	super.hit(damage, from_dir * 0.15, pierce, quiet)   # těžkého bosse skoro neodhodíš


## Kruh střel kolem bosse; gap = kolik střel za sebou vynechat (mezera, kudy proběhnout).
func ring(count: int, speed: float, offset := 0.0, gap := 0, tex: Texture2D = null) -> void:
	for i in count:
		if i < gap:
			continue
		shoot(Vector2.RIGHT.rotated(offset + TAU * i / count), speed, 3.0, tex)


## Vějíř střel směrem k robotovi.
func fan(count: int, speed: float, spread_deg := 16.0, tex: Texture2D = null) -> void:
	var base := direction_to_player().angle()
	for i in count:
		shoot(Vector2.RIGHT.rotated(base + (i - (count - 1) / 2.0) * deg_to_rad(spread_deg)), speed, 3.0, tex)
	Sfx.play("enemy_shoot", -2.0)


## Vyvolá pomocníka (místnost ho započítá, takže dveře zůstanou zavřené).
func summon(kind: String, pos: Vector2, opts := {}) -> void:
	if room and room.has_method("add_enemy"):
		var e: Node = room.add_enemy(kind, pos, opts)
		e.add_to_group("minions")
		Fx.sparks(room, pos, "white", 10, 60.0)


func die() -> void:
	if _dead:
		return
	Fx.explosion(get_parent(), position, true)
	Fx.explosion(get_parent(), position + Vector2(8, -6), true)
	super.die()
