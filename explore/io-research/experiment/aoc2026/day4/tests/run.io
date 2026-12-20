// Each run returns a list of failures. Run both suites even if one fails,
// then propagate the combined failure count as the shell exit status.
aocFailures := AoCTest run size
dayNFailures := DayNTest run size
System exit(aocFailures + dayNFailures)
