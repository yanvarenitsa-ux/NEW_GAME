extends Area2D

var direction := 1.0
var speed := 720.0
var lifetime := 2.4

func _ready() -> void:
    collision_layer = 0
    collision_mask = 1
    var collision := CollisionShape2D.new()
    var shape := CircleShape2D.new()
    shape.radius = 9
    collision.shape = shape
    add_child(collision)
    body_entered.connect(_on_body_entered)
    queue_redraw()

func launch(value: float) -> void:
    direction = value

func _physics_process(delta: float) -> void:
    global_position.x += direction*speed*delta
    lifetime -= delta
    if lifetime <= 0:
        queue_free()
    queue_redraw()

func _on_body_entered(body: Node2D) -> void:
    if body.has_method("take_hit"):
        body.take_hit()
    queue_free()

func _draw() -> void:
    draw_line(Vector2(-15,0),Vector2(12,0),Color("#f4c542"),7)
    draw_line(Vector2(12,0),Vector2(19,0),Color("#e97870"),7)
    draw_colored_polygon(PackedVector2Array([Vector2(-19,0),Vector2(-11,-5),Vector2(-11,5)]),Color("#d7c3a2"))
