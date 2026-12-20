// Base for all operations. A result wider than maxDigits is rejected and the
// display is left unchanged.
Operation := Object clone do(
    maxDigits := 4

    fit := method(result, display,
        if(result size > maxDigits, display, result)
    )
)
