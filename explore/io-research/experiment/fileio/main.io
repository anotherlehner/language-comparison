program1 := Object clone do(
    run := method(
        e := try (
            File with("test1.txt") openForReading foreachLine(line, writeln(line))
        ) 

        e catch(Exception,
            writeln("Error: ", e error)
        )
    )
)

program1 run