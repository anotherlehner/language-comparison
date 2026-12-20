// [A->B]: replaces every A in the display with B.
ReplaceOperation := Operation clone do(
    with := method(from, to,
        operation := self clone
        operation from := from asString
        operation to := to asString
        operation
    )

    apply := method(display,
        fit(display asMutable replaceSeq(from, to), display)
    )
)
