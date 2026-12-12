extends Node2D
class_name BanditEnemy

signal defeated

var health := 70
var max_health := 70
var speed := 82.0
var attack_timer := 0.0
var facing := -1

func _process(delta: float) -> void:
	attack_timer = maxf(0.0, attack_timer - delta)
	queue_redraw()

func pursue(target: Vector2, delta: float) -> void:
	if health <= 0:
		return
	var dx := target.x - global_position.x
	facing = 1 if dx > 0 else -1
	if absf(dx) > 64:
		global_position.x += signf(dx) * speed * delta
	elif attack_timer <= 0:
		attack_timer = 1.4
		get_tree().call_group("player", "take_damage", 12)

func take_damage(amount: int) -> void:
	health = maxi(0, health - amount)
	if health == 0:
		defeated.emit()
		queue_free()
	queue_redraw()

func _draw() -> void:
	draw_ellipse(Vector2(0,-2),Vector2(19,6),Color(0,0,0,0.2))
	draw_polygon(PackedVector2Array([Vector2(-13,-55),Vector2(13,-55),Vector2(19,-18),Vector2(-18,-18)]),PackedColorArray([Color("#9a4938")]))
	draw_circle(Vector2(0,-69),11,Color("#bd8d6d"))
	draw_rect(Rect2(-12,-78,24,6),Color("#352a25"))
	draw_line(Vector2(-6,-18),Vector2(-9,0),Color("#332c29"),7)
	draw_line(Vector2(7,-18),Vector2(10,0),Color("#332c29"),7)
