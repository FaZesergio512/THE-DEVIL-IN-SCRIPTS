extends Node

@export var muertes_necesarias : int = 20
var enemigos_derrotados : int = 0
var label_contador : Label

func _ready():
	# Ruta completa al Label dentro del jugador
	label_contador = get_tree().get_current_scene().get_node("ExamplePlayer/Control/Label")
	actualizar_ui()

func registrar_muerte():
	enemigos_derrotados += 1
	print("Enemigos eliminados: %d / %d" % [enemigos_derrotados, muertes_necesarias])
	actualizar_ui()

func actualizar_ui():
	if label_contador:
		label_contador.text = "Enemigos eliminados: %d / %d" % [enemigos_derrotados, muertes_necesarias]
