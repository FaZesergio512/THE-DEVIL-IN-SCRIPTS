extends Node3D

@export var daño: int = 60

@onready var raycast = $RayCast3D
@onready var animacion = $"Sketchfab_model/962dea90a6094360b03ec95ebcb90fdb_fbx/Object_2/RootNode/AnimationPlayer"
@onready var cooldown_timer = $CooldownTimer

var puede_disparar = true

func _ready():
	cooldown_timer.wait_time = 0.1  # 🔁 Más rápido para fusil
	cooldown_timer.one_shot = true
	cooldown_timer.connect("timeout", Callable(self, "_on_cooldown_timeout"))

func _physics_process(_delta):
	if visible and Input.is_action_pressed("shoot") and puede_disparar:
		disparar()

func _input(event):
	if event.is_action_pressed("inspect_weapon") and puede_disparar:
		if animacion:
			animacion.play("Armature|Saiga_Reload_Full")

func disparar():
	if not puede_disparar:
		return

	var jugador = get_tree().get_first_node_in_group("jugador")
	if jugador == null or jugador.current_ammo <= 0:
		print("⚠️ Sin munición.")
		return

	jugador.current_ammo -= 1
	jugador._actualizar_municion()

	puede_disparar = false
	cooldown_timer.start()

	if animacion:
		animacion.play("Armature|Saiga_Fire")

	raycast.force_raycast_update()
	if raycast.is_colliding():
		var objetivo = raycast.get_collider()
		if objetivo and objetivo.has_method("recibir_dano"):
			objetivo.recibir_dano(daño)

func _on_cooldown_timeout():
	puede_disparar = true
