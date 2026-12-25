extends Node


func StartTest(_test: UnitTest) -> void:
	_test\
		.Describe("Change consonant + y to ie before s (try + s).")\
			.Expects(Orthography.Process("try", "s"))\
			.ToBe("tries")\
		.Describe("Keep vowel + y before s (day + s).")\
			.Expects(Orthography.Process("day", "s"))\
			.ToBe("days")\
		.Describe("Add e before s after x (box + s).")\
			.Expects(Orthography.Process("box", "s"))\
			.ToBe("boxes")\
		.Describe("Add e before s after ch (church + s).")\
			.Expects(Orthography.Process("church", "s"))\
			.ToBe("churches")\
		.Describe("Change ie to y before ing (die + ing).")\
			.Expects(Orthography.Process("die", "ing"))\
			.ToBe("dying")\
		.Describe("Change consonant + y to i (happy + ness).")\
			.Expects(Orthography.Process("happy", "ness"))\
			.ToBe("happiness")\
		.Describe("Keep y before ing (try + ing).")\
			.Expects(Orthography.Process("try", "ing"))\
			.ToBe("trying")\
		.Describe("Keep y before an apostrophe (cry + 's).")\
			.Expects(Orthography.Process("cry", "'s"))\
			.ToBe("cry's")\
		.Describe("Drop e before a suffix starting with e (free + ed).")\
			.Expects(Orthography.Process("free", "ed"))\
			.ToBe("freed")\
		.Describe("Keep e after c before a (notice + able).")\
			.Expects(Orthography.Process("notice", "able"))\
			.ToBe("noticeable")\
		.Describe("Keep e after g before o (courage + ous).")\
			.Expects(Orthography.Process("courage", "ous"))\
			.ToBe("courageous")\
		.Describe("Drop silent e before a vowel (make + ing).")\
			.Expects(Orthography.Process("make", "ing"))\
			.ToBe("making")\
		.Describe("Drop e after u before a vowel (argue + ing).")\
			.Expects(Orthography.Process("argue", "ing"))\
			.ToBe("arguing")\
		.Describe("Keep double e before i (see + ing).")\
			.Expects(Orthography.Process("see", "ing"))\
			.ToBe("seeing")\
		.Describe("Keep ye before i (dye + ing).")\
			.Expects(Orthography.Process("dye", "ing"))\
			.ToBe("dyeing")\
		.Describe("Double the final consonant (run + ing).")\
			.Expects(Orthography.Process("run", "ing"))\
			.ToBe("running")\
		.Describe("Double the final consonant after qu (quit + er).")\
			.Expects(Orthography.Process("quit", "er"))\
			.ToBe("quitter")\
		.Describe("Do not double after two vowels (rain + ed).")\
			.Expects(Orthography.Process("rain", "ed"))\
			.ToBe("rained")\
		.Describe("Do not double x (fix + ed).")\
			.Expects(Orthography.Process("fix", "ed"))\
			.ToBe("fixed")\
		.Describe("Join directly when no rule matches (walk + ed).")\
			.Expects(Orthography.Process("walk", "ed"))\
			.ToBe("walked")\
		.Describe("Keep all caps when adding letters (TRY + S).")\
			.Expects(Orthography.Process("TRY", "S"))\
			.ToBe("TRIES")\
		.Describe("Keep all caps when doubling (RUN + ING).")\
			.Expects(Orthography.Process("RUN", "ING"))\
			.ToBe("RUNNING")
