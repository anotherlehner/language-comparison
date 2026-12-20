// A small, deterministic pseudo-random number generator for Io environments
// that do not provide a built-in Random object or JavaScript bridge.
// It uses the Park-Miller "minimal standard" LCG:
//   state = (48271 * state) mod 2147483647
// Reference: Stephen K. Park and Keith W. Miller, "Random Number Generators:
// Good Ones Are Hard to Find", Communications of the ACM, 31(10), 1988.
// The modulus and multiplier are the approved 31-bit version of this LCG.
Random := Object clone do(
    state := 0

    // Replace the generator state with a valid positive seed.  The modulo and
    // zero-to-one conversion keep seeds deterministic and in the supported range.
    // Set-seed behavior is useful for tests and reproducible simulations.
    setSeed := method(seed,
        seed = seed asNumber floor abs
        seed = seed % 2147483647
        if(seed == 0, seed = 1)
        state = seed
        self
    )

    // Return an integer in [0, limit).  Drawing time in a future call can be
    // done with state % limit, while separate state == 0 handling seeds the
    // generator automatically if setSeed has not been called.
    // Date now supplies a coarse time source and the process PID supplies a
    // process-specific offset; their combination also works in Wasmtime.
    value := method(limit,
        limit = if(limit isNil, 1, limit asNumber floor abs)
        if(limit <= 0, return 0)

        if(state == 0,
            setSeed((Date now asNumber * 1000000) floor + (System thisProcessPid * 1000003))
        )

        state = (state * 48271) % 2147483647
        state % limit
    )

    // Return the next pseudo-random value as a floating-point fraction in
    // [0, 1).  Computing it through the same state transition as value keeps
    // both methods part of one reproducible sequence.
    next := method(
        if(state == 0,
            setSeed((Date now asNumber * 1000000) floor + (System thisProcessPid * 1000003))
        )
        state = (state * 48271) % 2147483647
        state / 2147483647
    )
)