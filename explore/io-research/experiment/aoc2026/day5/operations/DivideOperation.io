// [/A]: divides the display by A, rounding down.
DivideOperation := Operation clone do(
    with := method(divisor,
        operation := self clone
        operation divisor := divisor asNumber
        operation
    )

    apply := method(display,
        fit((display asNumber / divisor) floor asString, display)
    )
)
