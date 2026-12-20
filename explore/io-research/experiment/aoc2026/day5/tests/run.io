// Each run returns a list of failures. Run all suites even if one fails,
// then propagate the combined failure count as the shell exit status.
suites := list(AoCTest, DayNTest, TreeTest, OperationsTest, PushDigitOperationTest,
    MultiplyOperationTest, DivideOperationTest, ReplaceOperationTest,
    OctalOperationTest, BackspaceOperationTest)
System exit(suites map(run size) sum)
