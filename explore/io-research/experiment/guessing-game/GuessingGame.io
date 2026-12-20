GuessingGame := Object clone do(

    secretNumber := 0
    attempts := 0

    startGame := method(
        secretNumber = Random value(101) floor
        attempts = 0

        writeln("\n================================")
        writeln("       NUMBER GUESSING GAME")
        writeln("================================")
        writeln("I'm thinking of a number between 0 and 100.")
        writeln("Can you guess what it is?\n")

        play
    )

    play := method(
        while(true,

            write("Enter your guess: ")
            guess := File standardInput readLine asNumber

            attempts = attempts + 1

            if(guess < secretNumber,
                writeln("Too low! Try a higher number.\n"),
                if(guess > secretNumber,
                    writeln("Too high! Try a lower number.\n"),
                    writeln("\nCongratulations! You got it!")
                    writeln("The number was: " .. secretNumber)
                    writeln("Attempts: " .. attempts)
                    break
                )
            )
        )
    )

    run := method(
        while(true,
            startGame

            write("\nPlay again? (y/n): ")
            answer := File standardInput readLine

            if(answer asLowercase != "y",
                writeln("\nThanks for playing!")
                break
            )
        )
    )
)

GuessingGame run
