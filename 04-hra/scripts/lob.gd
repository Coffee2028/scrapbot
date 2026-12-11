class_name Lob
extends Node2D
## Hozená věc (pánev roztaveného kovu, plechovka barvy): letí obloukem na místo,
## které je předem vidět jako blikající kroužek na zemi. Po dopadu rozhodí kruh střel
## a případně nechá kaluž barvy. Za letu nikoho nezraní – stačí uhnout z kroužku.

const PUDDLE := preload("res://scripts/paint_puddle.gd")

var from := Vector2.ZERO
var to := Vector2.ZERO
var time := 0.9            # jak dlouho letí
var bullets := 6           # kolik střel po dopadu rozhodí
var bullet_speed := 50.0
var bullet_tex: Texture2D
var puddle := false        # nechá po dopadu kaluž barvy
var _t := 0.0
var _sprite: Sprite2D


func setup(start: Vector2, target: Vector2, tex: Texture2D, flight_time := 0.9) -> Lob:
	from = start
	to = target
	time = flight_time
	bullet_tex = tex
	position = start
	return self


func _ready() -> void:
	z_index = 4
	add_to_group("lobs")
	_sprite = Sprite2D.new()
	_sprite.texture = bullet_tex
	_sprite.scale = Vector2(2, 2)
	add_child(_sprite)


func _process(delta: float) -> void:
	_t += delta
	var k := clampf(_t / time, 0.0, 1.0)
	position = from.lerp(to, k)
	_sprite.position.y = -sin(k * PI) * 34.0        # oblouk nahoru a dolů
	_sprite.rotation += delta * 8.0
	queue_redraw()
	if k >= 1.0:
		_land()


func _draw() -> void:
	# stín pod letící věcí a kroužek na místě dopadu (kreslí se vůči vlastní pozici)
	draw_circle(Vector2.ZERO, 3.0, Color(0, 0, 0, 0.35))
	var blink := 0.35 + 0.35 * float(int(_t * 10.0) % 2)
	draw_arc(to - position, 10.0, 0.0, TAU, 20, Color(1.0, 0.4, 0.3, blink), 1.0)


func _land() -> void:
	var room := get_parent()
	Sfx.play("paint" if puddle else "fire", -2.0)
	Fx.sparks(room, to, "orange", 12, 70.0)
	for i in bullets:
		var dir := Vector2.RIGHT.rotated(TAU * i / bullets + randf() * 0.3)
		var b := Bullet.new().setup(to + dir * 3.0, dir * bullet_speed, 1.0, 2.5, false)
		b.texture = bullet_tex
		room.add_child(b)
	if puddle:
		room.add_child(PUDDLE.new().setup(to))
	queue_free()
