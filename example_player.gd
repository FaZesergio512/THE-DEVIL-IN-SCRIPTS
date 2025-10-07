extends CharacterBody3D

const SPEED = 10
const JUMP_VELOCITY = 4.5
const TurnSpeed = 0.2

@export var max_vida: int = 100
var vida: int

@export var sensitivity: float = 0.003
@export var gravity: float = 9.8

@onready var geometry: MeshInstance3D = $Geometry
@onready var camera = $Camera3D
@onready var barra_vida = $Control/ProgressBar
@onready var sangre_overlay = $Control/Sangre
@onready var blood_texture = $Control/blood
@onready var label_municion = $Control/LabelMunicion

# Armas
@onready var arma_1 = $Camera3D/Arma
@onready var arma_2 = $Camera3D/pistola
@onready var arma_3 = $Camera3D/arma_3
@onready var arma_4 = $Camera3D/arma_4
@onready var arma_5 = $Camera3D/arma_5  # ✅ Nueva arma

var armas = []
var arma_actual = 0

# Munición
var current_ammo: int = 260
var max_ammo: int = 260

func _ready():
	add_to_group("jugador")
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

	vida = max_vida
	barra_vida.value = vida
	sangre_overlay.modulate.a = 0.0
	blood_texture.modulate.a = 0.0

	camera.current = true
	armas = [arma_1, arma_2, arma_3, arma_4, arma_5]  # ✅ Se añadió arma_5
	_mostrar_solo_arma(0)

	_actualizar_municion()

func add_ammo(amount: int):
	current_ammo = min(current_ammo + amount, max_ammo)
	_actualizar_municion()

func _actualizar_municion():
	label_municion.text = "Munición: %d/%d" % [current_ammo, max_ammo]

func take_damage(cantidad):
	vida -= cantidad
	vida = max(vida, 0)
	barra_vida.value = vida

	print("¡Jugador golpeado! Vida restante:", vida)

	sangre_overlay.modulate.a = 0.5
	blood_texture.modulate.a = 0.9
	await get_tree().create_timer(0.9).timeout
	sangre_overlay.modulate.a = 0.0
	blood_texture.modulate.a = 0.0

	if vida <= 0:
		morir()

func heal(cantidad):
	vida = clamp(vida + cantidad, 0, max_vida)
	barra_vida.value = vida
	print("💚 ¡Curado! Vida actual:", vida)

func morir():
	print("¡Has muerto!")
	get_tree().change_scene_to_file("res://Muerte.tscn")

func _input(event):
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * sensitivity)
		camera.rotate_x(-event.relative.y * sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, -1.2, 1.2)

	# Cambiar arma
	if Input.is_action_just_pressed("weapon_1"):
		_mostrar_solo_arma(0)
	elif Input.is_action_just_pressed("weapon_2"):
		_mostrar_solo_arma(1)
	elif Input.is_action_just_pressed("weapon_3"):
		_mostrar_solo_arma(2)
	elif Input.is_action_just_pressed("weapon_4"):
		_mostrar_solo_arma(3)
	elif Input.is_action_just_pressed("weapon_5"):  # ✅ Tecla para arma 5
		_mostrar_solo_arma(4)

	# Disparo
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if arma_actual < armas.size() and armas[arma_actual].has_method("disparar"):
			armas[arma_actual].disparar()

func _mostrar_solo_arma(indice):
	for i in range(armas.size()):
		if armas[i]:
			armas[i].visible = i == indice
	arma_actual = indice

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var input_dir := Input.get_vector("left", "right", "up", "down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	if direction.length() > 0:
		var lookDir = atan2(-velocity.x, -velocity.z)
		geometry.rotation.y = lerp_angle(geometry.rotation.y, lookDir, TurnSpeed)

	move_and_slide()
