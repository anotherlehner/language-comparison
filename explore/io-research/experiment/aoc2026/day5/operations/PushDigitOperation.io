// [digit]: puts a digit into the display, replacing a lone 0.
PushDigitOperation := Operation clone do(
    with := method(digit,
        operation := self clone
        operation digit := digit asString
        operation
    )

    apply := method(display,
        fit(if(display == "0", digit, display .. digit), display)
    )
)
