extends CharacterBody3D

enum States {
	Walking,
	Pursuit
}

@export var walkSpeed : float = 3.0
@export var runSpeed : float = 6.0
@export var vida: int = 500 
@export var color_danio: Color = Color(1, 0, 0)  
@export var tiempo_color: float = 0.2  

@onready var follow_target_3d: FollowTarget3D = $FollowTarget3D
@onready var random_target_3d: RandomTarget3D = $RandomTarget3D


var state : States = States.Walking
var target : Node3D
var color_original
var puede_hacer_dano = true

func _ready() -> void:    
	ChangeState(States.Walking)


func _process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

func ChangeState(newState : States) -> void:
	state = newState
	match state:
		States.Walking:
			follow_target_3d.ClearTarget()
			follow_target_3d.Speed = walkSpeed
			follow_target_3d.SetFixedTarget(random_target_3d.GetNextPoint())
			target = null
		States.Pursuit:
			follow_target_3d.Speed = runSpeed
			follow_target_3d.SetTarget(target)

func _on_follow_target_3d_navigation_finished() -> void:
	follow_target_3d.SetFixedTarget(random_target_3d.GetNextPoint())

func _on_simple_vision_3d_get_sight(body: Node3D) -> void:
	target = body
	ChangeState(States.Pursuit)

func _on_simple_vision_3d_lost_sight() -> void:
	ChangeState(States.Walking)

func recibir_dano(cantidad):
	vida -= cantidad
	print("¡Enemigo golpeado! Vida restante:", vida)



	if vida <= 0:
		morir()

func morir():
	print("¡Enemigo eliminado!")

	# 🧠 Registrar muerte en GameManager si existe
	if get_tree().get_current_scene().has_node("GameManager"):
		var gm = get_tree().get_current_scene().get_node("GameManager")
		gm.registrar_muerte()

	queue_free()

func _on_daño_area_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and puede_hacer_dano:
		body.take_damage(20)  # Cambia la cantidad de daño si deseas
		puede_hacer_dano = false
		await get_tree().create_timer(1.0).timeout  # Tiempo entre daños
		puede_hacer_dano = true
