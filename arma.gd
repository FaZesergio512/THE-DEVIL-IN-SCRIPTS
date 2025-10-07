extends Node3D

@export var daño: int = 150
@onready var animation_player = $AnimationPlayer
@onready var raycast = $RayCast3D
@onready var cooldown_timer = $CooldownTimer

var puede_disparar = true

func _ready():
	cooldown_timer.connect("timeout", Callable(self, "_on_cooldown_timeout"))

func _input(event):
	if not visible:
		return  # 🚫 No disparar si el arma no está activa

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		disparar()

func disparar():
	if not puede_disparar:
		print("⏳ Esperando cooldown...")
		return

	var jugador = get_tree().get_first_node_in_group("jugador")
	if jugador == null:
		print("❌ No se encontró al jugador.")
		return

	if jugador.current_ammo <= 0:
		print("⚠️ Sin munición. No se puede disparar.")
		return

	puede_disparar = false
	cooldown_timer.start()

	jugador.current_ammo -= 1
	jugador._actualizar_municion()
	print("💥 Disparo. Munición restante:", jugador.current_ammo)

	animation_player.play("disparo")

	raycast.force_raycast_update()
	if raycast.is_colliding():
		var objetivo = raycast.get_collider()
		print("Impacto con:", objetivo)
		if objetivo and objetivo.has_method("recibir_dano"):
			objetivo.recibir_dano(daño)
			print("🩸 Daño aplicado:", daño)
	else:
		print("No impactó nada")

func _on_cooldown_timeout():
	puede_disparar = true
