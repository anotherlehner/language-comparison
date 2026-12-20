# Notes

QUESTION1: what is the shortest sequence that is a workable sub-repetition?

QUESTION2: how do we generate all the possible sequences in order to test them for validity?

## Input 1

```
rgbrgbrgbr
```

We could iterate through our cycle of "roygbv" and find the first complete cycle in the line? Lines are guaranteed to be in order and repetitive so there must be a simple cycle that can be detected. Most of the puzzle input, however, is NOT like this, if any.

## Input 2

```
o??v???y
```

This is the core of the puzzle, the other inputs are special cases. Detecting a minimum cycle to fill the gaps is a bit harder. One answer to this puzzle is given in the description as `ovyvo`. (`ovyvoovy`)

Symbols can repeat also, I saw a line with `rr` in it but this is somewhat limited because it would have to be repetitious over cycles.

- for each character in the input
    - if the character is given then add it to the instructions list (because it has to exist?)
    - if the character is a question mark then ??????
    - stop when?

What if we made all the cycles that would create a repetition and then choose the shortest one?

One from the real data is `r???rb??`. I can see this could be filled by `rb` and make `rbrbrbrb`. But how would a program detect that?

```
rg?rgbr
```

What if the whole line is a full bar code? We could replace the ? mark with every letter of the cycle roygbv. We could then determine which of the replaced ones are 1-valid sequences and then 2-which is the shortest?

```
rgrrgbr
rgorgbr
rgyrgbr
rggrgbr
rgbrgbr
rgvrgbr
```

Only one of these is a valid code: `rgbrgbr`.

Then we find the shortest sequence: `rgb`?

The number of required expansions would be massive though. Lines with many characters would generate millions of combinations! 8 seems to be the maximum size of the codes in the real data file.

What if instead of fully generating the sequences we used a graph where each question mark was a branching into all 6 roygbv symbols? We could then do a depth or breadth first search for the first shortest valid code?

None of this above will work because it'll take waaaaay too long.

Ho do we constrain the problem?

The letters in the repetition have to be the ones in the string itself, or any if it's all question marks.

```
rgbrgbr

r has to be in it
g has to be in it
b has to be in it
?
```

```
o??v???y
o has to be in it
?
?
v has to be in it
?
?
?
y has to be in it
```

o??v???y / ovyvo

ovy

oVYvOOVy

we're walking through a repetition so there must be a modulus

if position 1 is an 'o' then there must be a question mark or an 'o' at a matching modulus position

the repetition can be length 1 to length of the line (max: n)

if we keep track of the positions that must be certain symbol and gradually increase the modulus length until we find all the symbols?

o (put in mod cycle)
? (using mod 1 calculate mod cycle position: 1, ok, put an o)
? (using mod 1 calculate mod cycle position: 1, ok, put an o)
v (not in mod cycle, throw out... add to mod cycle 2, "ov")

o (in mod cycle at this position, ok)
? (v at this mod position, ok)
? (o at this mod position, ok)
v (v at this mod position, ok)
? (o)
? (v)
? (o)
y (not in mod 2 cycle, throw out, put in mod position 3, "ovy")

o (ok)
? (v)
? (y)
v (o, doesn't match mod position, throw out, put v, now mod cycle is "ovyv")

o (o)
? (v)
? (y)
v (v)
? (o)
? (v)
? (y)
y (v, not in mod 4 cycle, throw out, now "ovyvy")

ovyvy seems to work, does ovyvo also work?

Not quite... this only works in some cases where the requirement chars are in order. What I'm missing is replacing empty slots in the positional mod cycle with some other character to fill out the pattern, such as "r".

Basically a string like `??bg?v??` will become `bgvbbbbbb...` using the above method but we instead need just `?v?bg` and then replace `?` with `r` and we get `rvbg`. How do we get `v` at position 0? 5 % 4 = 1, so v would go in position 1 of the requirements.

Aha! So I had a mistake in my code...

In my loop I was checking whether the character was NOT IN my mod cycle list but I also was checking if the character DIDNT MATCH the position in the mod cycle, this second part is wrong (thanks Peter Norvig!). What I should do instead is end the loop early if the characters don't match.

The second thing I was missing was at the end of the process you end up with a mod cycle list with holes in it like "b?vg" but you want "brvg". I think you can just put a default color in there and that seems to work.

## Part 2

Is actually incredibly simple if you have a fast part 1, which I appear to... it only took a few seconds. We just needed to remove all the newlines from the input file and recalculate on one very long barcode instead of one per line.

## Thoughts

Today's puzzle was very hard for me, I guess I'm not used to this sort of thing.

I needed the following hints:

- since we have a repeating pattern in our string we can use a small "modulus cycle" to hold the pattern and loop through the barcode using modulus addressing
- constrain the problem using the letters that appear in the list, put r's for the rest of the holes
- do not insert the char that doesn't match, only insert when there's an empty hole

How could I have figured these out for myself?

- seeing the presence of a repeating short pattern in the string should point me to at least thinking about modulus
- closer inspection of exactly what the intermediate output looks like probably would have helped me discover my insert mistake
- ?

One annoying thing about testing was that I had an algorithm that _looked_ like it worked on all the test cases and test file but did not work on the final file, that was my insertion mistake.

Lastly I spent far too long at the beginning thinking about how I might generate a lot of strings or use a graph and DFS/BFS to find valid string paths through a graph before stumbling on the modulus idea. The modulus idea unlocked the rest.

## How am I liking Io?

- not having elseif is annoying
- lack of some documentation is annoying
- love the readability
- had some conditional that was doing nothing but wasn't failing, hard to spot that one
- webassembly errors; i got some hard to read/understand errors with missing parens and other quirks
- unit testing from the start was great and helped iteration speed, though I had a couple typos which confused me!