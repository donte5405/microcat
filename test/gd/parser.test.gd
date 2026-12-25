extends Node


func StartTest(_test: UnitTest) -> void:
	var _parser := StrokeParser.new()
	_test\
		.Describe("Push a valid stroke (TEFT).")\
			.Expects(_parser.Push("TEFT"))\
			.ToBe(true)\
		.Describe("Read valid stroke (TEFT) with GetLineStrokes().")\
			.Expects(_parser.GetLineStrokes()[0])\
			.ToBe("TEFT")\
		.Describe("Read valid stroke (TEFT) with GetStrokes().")\
			.Expects(_parser.GetStrokes()[0])\
			.ToBe("TEFT")\
		.Describe("Push another valid stroke (H-L).")\
			.Expects(_parser.Push("H-L"))\
			.ToBe(true)\
		.Describe("Read valid stroke INDEX 0 (TEFT) with GetLineStrokes().")\
			.Expects(_parser.GetLineStrokes()[0])\
			.ToBe("TEFT")\
		.Describe("Read valid stroke INDEX 0 (TEFT) with GetStrokes().")\
			.Expects(_parser.GetStrokes()[0])\
			.ToBe("TEFT")\
		.Describe("Read valid stroke INDEX 1 (H-L) with GetLineStrokes().")\
			.Expects(_parser.GetLineStrokes()[1])\
			.ToBe("H-L")\
		.Describe("Read valid stroke INDEX 1 (H-L) with GetStrokes().")\
			.Expects(_parser.GetStrokes()[1])\
			.ToBe("H-L")\
		.Describe("Pop a stroke out (H-L).")\
			.Expects(_parser.Pop())\
			.ToBe(true)\
		.Describe("Read valid leftover strokes (TEFT) with GetLineStrokes().")\
			.Expects(_parser.GetLineStrokes()[0])\
			.ToBe("TEFT")\
		.Describe("Read valid leftover strokes (TEFT) with GetStrokes().")\
			.Expects(_parser.GetStrokes()[0])\
			.ToBe("TEFT")
		
	_parser.Clear()
	_test\
		.Describe("Clear() all strokes.")\
			.Expects(_parser.GetStrokes().size())\
			.ToBe(0)
