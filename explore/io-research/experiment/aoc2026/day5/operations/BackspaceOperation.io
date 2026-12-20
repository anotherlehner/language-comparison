// [bksp]: removes the rightmost digit; a lone digit becomes 0.
BackspaceOperation := Operation clone do(
    apply := method(display,
        fit(if(display size == 1, "0", display exSlice(0, display size - 1)), display)
    )
)
