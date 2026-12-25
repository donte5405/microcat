extends Node


func StartTest(_test: UnitTest) -> void:
	var _lb := LineBreak.new("TPR-RPL", "{.}{^\n^}{-|}")
	_test\
		.Describe("Stroke 'TPR-RPL'.")\
			.Expects(_lb.Stroke)\
			.ToBe("TPR-RPL")\
		.Describe("Left side is '{.}{^}'")\
			.Expects(_lb.InsertBefore)\
			.ToBe("{.}{^}")\
		.Describe("Right side is '{.}{^}'")\
			.Expects(_lb.InsertAfter)\
			.ToBe("{^}{-|}")
	
	_lb = LineBreak.new("R*R", "{^\n}{^}{-|}")
	_test\
		.Describe("Stroke 'R*R'.")\
			.Expects(_lb.Stroke)\
			.ToBe("R*R")\
		.Describe("Left side is '{^}'")\
			.Expects(_lb.InsertBefore)\
			.ToBe("{^}")\
		.Describe("Right side is '{}{^}{-|}'")\
			.Expects(_lb.InsertAfter)\
			.ToBe("{}{^}{-|}")
	
	_lb = LineBreak.new("R-R", "{^~|\n^}")
	_test\
		.Describe("Stroke 'R-R'.")\
			.Expects(_lb.Stroke)\
			.ToBe("R-R")\
		.Describe("Left side is '{^~|}'")\
			.Expects(_lb.InsertBefore)\
			.ToBe("{^~|}")\
		.Describe("Right side is '{^}'")\
			.Expects(_lb.InsertAfter)\
			.ToBe("{^}")
