// [*A]: multiplies the display by A.
MultiplyOperation := Operation clone do(
    with := method(factor,
        operation := self clone
        operation factor := factor asNumber
        operation
    )

    apply := method(display,
        fit((display asNumber * factor) asString, display)
    )
)
