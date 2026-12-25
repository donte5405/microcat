extends CanvasItem


signal QuitPopup()
signal CloseQuitPopup()


func _ready():
	get_tree().auto_accept_quit = false


func _input(_e: InputEvent) -> void:
	if _e.is_action_pressed("ui_accept") && visible:
		Quit()
	if _e.is_action_pressed("ui_cancel"):
		call_deferred("hide")


func _notification(_what):
	if _what == NOTIFICATION_WM_QUIT_REQUEST:
		show()


func Quit():
	get_tree().quit(0)


func _VisibilityChanged():
	if visible:
		emit_signal("QuitPopup")
	else:
		emit_signal("CloseQuitPopup")
