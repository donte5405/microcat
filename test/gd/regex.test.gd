extends Node


func StartTest(_test: UnitTest):
	var _regex := StrokeRegex.new()
	add_child(_regex)
	_test\
		.Describe("'#STKPWHRAOEUFRPBLGTSDZ' must be accepted.")\
			.Expects(_regex.IsValid("#STKPWHRAOEUFRPBLGTSDZ"))\
			.ToBe(true)\
		.Describe("'#STKPWHRAO*EUFRPBLGTSDZ' must be accepted.")\
			.Expects(_regex.IsValid("#STKPWHRAO*EUFRPBLGTSDZ"))\
			.ToBe(true)\
		.Describe("'SPHROLG' must be accepted.")\
			.Expects(_regex.IsValid("SPHROLG"))\
			.ToBe(true)\
		.Describe("'R-R' must be accepted.")\
			.Expects(_regex.IsValid("R-R"))\
			.ToBe(true)\
		.Describe("'*' must be accepted.")\
			.Expects(_regex.IsValid("*"))\
			.ToBe(true)\
		.Describe("'#' must be accepted.")\
			.Expects(_regex.IsValid("#"))\
			.ToBe(true)\
		.Describe("'-' must be denied.")\
			.Expects(_regex.IsValid("-"))\
			.ToBe(false)\
		.Describe("'HELLO' must be denied.")\
			.Expects(_regex.IsValid("HELLO"))\
			.ToBe(false)
