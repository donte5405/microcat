extends Node
class_name UnitTest


var _RecentTestStep := 0
var _RecentTestDesc = ""
var _RecentTestValue = null
var _RecentTestResult := true

export(NodePath) var _TextBoxNodePath
export(Array, String, FILE, "*.gd") var _TestScripts = []

onready var _TextBox = get_node(_TextBoxNodePath) as RichTextLabel


func _ready():
	_TextBox.text = ""
	for _test in _TestScripts:
		if !_RecentTestResult:
			return
		_TextBox.text += "---- Test for '" + _test + "' ----\n"
		var _node = load(_test).new()
		add_child(_node)
		_node.StartTest(self)
		# Expects a `Node` that has `func StartTest(_test: UnitTest):`


func Describe(_description: String) -> UnitTest:
	if _RecentTestResult and _RecentTestStep == 0:
		_RecentTestDesc = _description
		_RecentTestStep = 1
	return self


func Expects(_value) -> UnitTest:
	if _RecentTestResult and (_RecentTestStep == 0 or _RecentTestStep == 1):
		_RecentTestValue = _value
		_RecentTestStep = 2
	return self


func ToBe(_value) -> UnitTest:
	if _RecentTestResult and _RecentTestStep == 2:
		_RecentTestResult = (_RecentTestValue == _value)
		if _RecentTestResult:
			_TextBox.text += str("> PASS ::: '", _RecentTestDesc + "\n")
		else:
			_TextBox.text += str("! ERR ::: '", _RecentTestDesc, "', expects value to be '", _value, "' but got '", _RecentTestValue, "' instead.\n")
		_RecentTestStep = 0
	return self
