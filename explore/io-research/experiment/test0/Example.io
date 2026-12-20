Example := Object clone do(
    something := method(
        // This is just a placeholder for the actual implementation
        42
    )

    numberConstant := 100

    methodThatPrintsSomething := method(
        result := self something
        ("The result is: " .. result) println
    )
)