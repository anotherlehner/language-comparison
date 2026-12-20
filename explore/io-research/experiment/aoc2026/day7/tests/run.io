// Each run returns a list of failures. Run all suites even if one fails,
// then propagate the combined failure count as the shell exit status.
aocFailures := AoCTest run size
parserFailures := Day7ParserTest run size
assignmentFailures := AssignmentTest run size
offsetFailures := OffsetTest run size
betweenFailures := BetweenTest run size
coordinateFailures := CoordinateTest run size
dayNFailures := DayNTest run size
System exit(aocFailures + parserFailures + assignmentFailures + offsetFailures + betweenFailures + coordinateFailures + dayNFailures)
