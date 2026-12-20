// Io side of the guessing game. All game I/O (prompts, reading guesses) lives here.
// Randomness comes directly from JavaScript through the JS bridge.

max := 100
secret := ((JS Math random) * max) floor + 1

writeln("=== Number Guessing Game (Io on WebAssembly) ===")
writeln("I'm thinking of a number between 1 and ", max, ".")

attempts := 0
done := false
while(done not,
    write("Your guess: ")
    File standardOutput flush
    line := JS ioReadGuess await
    if(line isNil, writeln("\nGoodbye! The number was ", secret, "."); break)
    guess := line strip asNumber
    if(guess isNan, writeln("Please enter a number."); continue)
    attempts = attempts + 1
    if(guess < secret, writeln("Too low!"),
        if(guess > secret, writeln("Too high!"),
            writeln("Correct! You got it in ", attempts, " attempts.")
            done = true))
)
