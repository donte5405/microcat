extends Node


signal InputEnabled()
signal InputDisabled()


func Enable():
	emit_signal("InputEnabled")


func Disable():
	emit_signal("InputDisabled")
