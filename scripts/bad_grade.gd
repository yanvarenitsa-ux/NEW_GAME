extends Area2D

var base_x := 0.0
var base_y := 0.0
var phase := 0.0
var travel := 42.0
var speed := 1.7

func _ready() -> void:
    collision_layer = 0
    collision_mask = 1
    base_x = global_position.x
    base_y = global_position.y
    phase = base_x * 0.013
    var collision := CollisionShape2D.new()
    var shape := CircleShape2D.new()
    shape.radius = 19
    collision.shape = shape
    add_child(collision)
    body_entered.connect(_on_body_entered)
    queue_redraw()

func _process(_delta: float) -> void:
    global_position.x = base_x + sin(Time.get_ticks_msec() / 1000.0 * speed + phase) * travel
    global_position.y = base_y + sin(Time.get_ticks_msec() / 600.0 + phase) * 9.0

func _on_body_entered(body: Node2D) -> void:
    if body.has_method("take_damage"):
        body.take_damage()

func _draw() -> void:
    draw_circle(Vector2.ZERO, 18, Color("#d94e58"))
    draw_circle(Vector2.ZERO, 12, Color("#fff1e8"))
    draw_line(Vector2(-7,-6),Vector2(7,6),Color("#b63b49"),4)
    draw_line(Vector2(-7,6),Vector2(7,-6),Color("#b63b49"),4)
