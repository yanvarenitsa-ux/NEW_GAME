extends CharacterBody2D

var health := 3
var patrol_time := 0.0

func _ready() -> void:
    add_to_group("enemies")
    var collision := CollisionShape2D.new()
    var shape := CapsuleShape2D.new()
    shape.radius = 22
    shape.height = 66
    collision.shape = shape
    collision.position = Vector2(0,-33)
    add_child(collision)

func _physics_process(delta: float) -> void:
    patrol_time += delta
    velocity.x = sin(patrol_time*1.2)*65.0
    if not is_on_floor():
        velocity.y += 1400.0*delta
    move_and_slide()
    queue_redraw()

func take_hit() -> void:
    health -= 1
    position.x += 45
    if health <= 0:
        queue_free()

func _draw() -> void:
    draw_rect(Rect2(-19,-49,38,42),Color("#f1f0e8"))
    draw_circle(Vector2(0,-62),19,Color("#e8b58c"))
    draw_arc(Vector2(0,-66),19,PI,TAU,16,Color("#54443e"),8)
    draw_circle(Vector2(-7,-62),2.5,Color("#292d3a"))
    draw_circle(Vector2(7,-62),2.5,Color("#292d3a"))
    draw_line(Vector2(-8,-52),Vector2(8,-52),Color("#9e4545"),2)
    draw_line(Vector2(-10,-7),Vector2(-13,0),Color("#343d55"),7)
    draw_line(Vector2(10,-7),Vector2(13,0),Color("#343d55"),7)
    draw_line(Vector2(20,-38),Vector2(34,-22),Color("#f5d34f"),5)
    draw_circle(Vector2(36,-19),5,Color("#8ce8ff"))
