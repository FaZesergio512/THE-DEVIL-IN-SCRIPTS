extends Node3D

@export var daño: int = 40  # Pistola, menos daño

@onready var animation_player = $AnimationPlayer
@onready var raycast = $RayCast3D
@onready var cooldown_timer = $CooldownTimer

var puede_disparar = true

func _ready():
	cooldown_timer.connect("timeout", Callable(self, "_on_cooldown_timeout"))

func _input(event):
	if visible and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		disparar()

func disparar():
	if not puede_disparar:
		print("⏳ Pistola en cooldown...")
		return

	var jugador = get_tree().get_first_node_in_group("jugador")
	if jugador == null:
		print("❌ No se encontró al jugador.")
		return

	if jugador.current_ammo <= 0:
		print("⚠️ Sin munición para pistola.")
		return

	# Bloquea disparo
	puede_disparar = false
	cooldown_timer.start()

	# Resta munición
	jugador.current_ammo -= 1
	jugador._actualizar_municion()
	print("💥 Pistola disparada. Munición restante:", jugador.current_ammo)

	# Animación
	animation_player.play("pistola")  # Usa el nombre correcto exacto

	# RayCast
	raycast.force_raycast_update()
	if raycast.is_colliding():
		var objeto = raycast.get_collider()
		print("Impacto con:", objeto)

		if objeto and objeto.has_method("recibir_dano"):
			objeto.recibir_dano(daño)
			print("Daño aplicado:", daño)
	else:
		print("No impactó nada")

func _on_cooldown_timeout():
	puede_disparar = true
