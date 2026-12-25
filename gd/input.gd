extends Node
# TODO: Can't be tested easily.


signal StrokeIssued(_stroke)
signal TapeIssued(_tape)


var _Enabled := true

var _PressedKeys := []
var _PressedKeyCount := 0

var RecentStroke := ""
var RecentStrokeTape := ""

var _KeyMaps: Dictionary = load("res://gd/inputmap.gd").GetMap()
var _KeyTemplates := _KeyMaps.keys()


func Disable():
	_Enabled = false


func Enable():
	_Enabled = true


func ClearPressedKeys():
	_PressedKeys = _KeyTemplates.duplicate()


func GetPressedKeysAsTape() -> String:
	return "".join(_PressedKeys)


func GetParsableKeys() -> String:
	return "".join(GetPressedKeysAsTape().split(" "))


func _ready():
	for _i in _KeyTemplates.size():
		_KeyTemplates[_i] = " "
	ClearPressedKeys()


func _input(_e: InputEvent) -> void:
	if !_Enabled:
		return

	for _action in _KeyMaps:
		var _key: Dictionary = _KeyMaps[_action]
		if _e.is_action_pressed(_action, true):
			if _PressedKeys[_key.order] == " ":
				_PressedKeyCount += 1
				_PressedKeys[_key.order] = _key.code
		if _e.is_action_released(_action, true):
			if _PressedKeys[_key.order] != " ":
				_PressedKeyCount -= 1
				if _PressedKeyCount == 0:
					if GetParsableKeys() != "*":
						if (
							_PressedKeys[_KeyMaps.key_A.order] == " " &&\
							_PressedKeys[_KeyMaps.key_O.order] == " " &&\
							_PressedKeys[_KeyMaps.key_E.order] == " " &&\
							_PressedKeys[_KeyMaps.key_U.order] == " "
						) and (
							_PressedKeys[_KeyMaps.key_RF.order] != " " ||\
							_PressedKeys[_KeyMaps.key_RR.order] != " " ||\
							_PressedKeys[_KeyMaps.key_RP.order] != " " ||\
							_PressedKeys[_KeyMaps.key_RB.order] != " " ||\
							_PressedKeys[_KeyMaps.key_RL.order] != " " ||\
							_PressedKeys[_KeyMaps.key_RG.order] != " " ||\
							_PressedKeys[_KeyMaps.key_RT.order] != " " ||\
							_PressedKeys[_KeyMaps.key_RS.order] != " " ||\
							_PressedKeys[_KeyMaps.key_RD.order] != " " ||\
							_PressedKeys[_KeyMaps.key_RZ.order] != " "
						) and (
							_PressedKeys[_KeyMaps.key_asterisk.order] != "*"
						):
							_PressedKeys[_KeyMaps.key_asterisk.order] = "-"
					RecentStroke = GetParsableKeys()
					RecentStrokeTape = GetPressedKeysAsTape()
					emit_signal("StrokeIssued", GetParsableKeys())
					emit_signal("TapeIssued", GetPressedKeysAsTape())
					ClearPressedKeys()
