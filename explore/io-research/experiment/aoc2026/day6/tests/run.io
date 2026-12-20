// Each run returns a list of failures. Run all suites even if one fails,
// then propagate the combined failure count as the shell exit status.
aocFailures := AoCTest run size
coordinateFailures := CoordinateTest run size
graphFailures := GraphTest run size
gridFailures := GridTest run size
dayNFailures := DayNTest run size
System exit(aocFailures + coordinateFailures + graphFailures + gridFailures + dayNFailures)
