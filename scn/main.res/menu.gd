extends CanvasItem


signal MenuClosed()
signal MenuOpened()


func _visibility_changed():
	if visible:
		emit_signal("MenuOpened")
	else:
		emit_signal("MenuClosed")
