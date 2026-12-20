// [oct]: replaces the display with its octal representation.
OctalOperation := Operation clone do(
    apply := method(display,
        number := display asNumber
        if(number == 0, return "0")
        digits := ""
        while(number > 0,
            digits = (number % 8) asString .. digits
            number = (number / 8) floor
        )
        fit(digits, display)
    )
)
