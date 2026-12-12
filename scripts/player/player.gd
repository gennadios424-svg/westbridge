extends CharacterBody2D

@export var move_speed: float = 150.0
@export var world_bounds := Rect2(Vector2(24, 24), Vector2(1512, 852))

var facing := Vector2.DOWN
var walking := false

func _ready() -> void:
    _register_controls()

func _register_controls() -> void:
    _add_key_action("move_up", KEY_W)
    _add_key_action("move_up", KEY_UP)
    _add_key_action("move_down", KEY_S)
    _add_key_action("move_down", KEY_DOWN)
    _add_key_action("move_left", KEY_A)
    _add_key_action("move_left", KEY_LEFT)
    _add_key_action("move_right", KEY_D)
    _add_key_action("move_right", KEY_RIGHT)

func _add_key_action(action_name: String, key: Key) -> void:
    if not InputMap.has_action(action_name):
        InputMap.add_action(action_name)
    var event := InputEventKey.new()
    event.keycode = key
    if not InputMap.action_has_event(action_name, event):
        InputMap.action_add_event(action_name, event)

func _physics_process(_delta: float) -> void:
    var direction := Vector2.ZERO
    direction.x = Input.get_axis("move_left", "move_right")
    direction.y = Input.get_axis("move_up", "move_down")
    direction = direction.normalized()

    walking = direction.length() > 0.05
    if walking:
        facing = direction
    velocity = direction * move_speed
    move_and_slide()

    global_position.x = clampf(global_position.x, world_bounds.position.x, world_bounds.end.x)
    global_position.y = clampf(global_position.y, world_bounds.position.y, world_bounds.end.y)
    queue_redraw()

func _draw() -> void:
    # Pixel-art shadow
    draw_circle(Vector2(0, 7), 7.0, Color(0.08, 0.09, 0.10, 0.35))
    # Legs
    var step := 2.0 if walking and Engine.get_physics_frames() % 16 < 8 else 0.0
    draw_rect(Rect2(Vector2(-6, 1 + step), Vector2(5, 7)), Color("#26364a"))
    draw_rect(Rect2(Vector2(1, 1 - step), Vector2(5, 7)), Color("#26364a"))
    # Jacket and arms
    draw_rect(Rect2(Vector2(-7, -9), Vector2(14, 13)), Color("#3479a8"))
    draw_rect(Rect2(Vector2(-9, -7), Vector2(3, 9)), Color("#285e83"))
    draw_rect(Rect2(Vector2(6, -7), Vector2(3, 9)), Color("#285e83"))
    # Neck and head
    draw_rect(Rect2(Vector2(-3, -13), Vector2(6, 5)), Color("#c98d68"))
    draw_rect(Rect2(Vector2(-6, -21), Vector2(12, 10)), Color("#d9a17c"))
    draw_rect(Rect2(Vector2(-7, -22), Vector2(14, 4)), Color("#30251f"))
    draw_rect(Rect2(Vector2(-5, -17), Vector2(2, 2)), Color("#24201e"))
    draw_rect(Rect2(Vector2(3, -17), Vector2(2, 2)), Color("#24201e"))
