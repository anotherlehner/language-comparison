# Notes

We could convert the buttons into two types: numbers, and operations?

We can start by accepting `0` because that will always be one.

Then we could choose a number first and then do a depth-first search of a tree containing the different operation combinations? We would only need to go to a depth of three. Capture all the numbers generated into a map and then print them sorted with the graph path for each one. Not sure how long that would take. `0` could be the tree root. We could bail out on paths where the number generated matches anything already in the map.

We could go through numbers from 1 to ? and figure out how to generate that number by using the buttons available? This seems less ideal than the above graph approach though. 