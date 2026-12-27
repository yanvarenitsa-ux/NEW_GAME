extends Area2D

var direction := Vector2.RIGHT
var speed := 420.0
var lifetime := 3.0
var attack_kind := "physics"

func _ready() -> void:
    collision_layer = 0
    collision_mask = 1
    var collision := CollisionShape2D.new()
    var shape := CircleShape2D.new()
    shape.radius = 13
    collision.shape = shape
    add_child(collision)
    body_entered.connect(_on_body_entered)
    queue_redraw()

func configure(kind: String, aim: Vector2) -> void:
    attack_kind = kind
    direction = aim.normalized()
    if attack_kind == "math":
        speed = 520.0
    elif attack_kind == "craft":
        speed = 300.0
    else:
        speed = 440.0
    queue_redraw()

func _physics_process(delta: float) -> void:
    global_position += direction * speed * delta
    lifetime -= delta
    if lifetime <= 0.0:
        queue_free()

func _on_body_entered(body: Node2D) -> void:
    if body.has_method("take_damage"):
        body.take_damage()
    queue_free()

func _draw() -> void:
    if attack_kind == "physics":
        draw_circle(Vector2.ZERO, 12, Color("#6fe7ff"))
        draw_arc(Vector2.ZERO, 17, 0, TAU, 20, Color("#d9fbff"), 3)
    elif attack_kind == "math":
        draw_colored_polygon(PackedVector2Array([Vector2(-15,-5),Vector2(15,-5),Vector2(15,5),Vector2(-15,5)]), Color("#e8bf54"))
        draw_line(Vector2(-8,-5),Vector2(-8,5),Color("#75552c"),2)
        draw_line(Vector2(0,-5),Vector2(0,5),Color("#75552c"),2)
    else:
        draw_rect(Rect2(-13,-10,26,20),Color("#a8b1bd"))
        draw_rect(Rect2(-18,-5,36,7),Color("#80502f"))
