# Rather Do

Sometimes I want to ask myself which is my top choice out of several
options, but I have a hard time not being influenced in the face of
so much information, all the comparisons, and staying organized. What I
think I need is a little application that I can stick a bunch of things
into and have it repeatedly ask me about comparisons between them in order
to derive an ordering based on how I answer those questions.

You might want to decide what programming language is your favorite, for
whatever reason -- to start a fight, whatever -- then you would put some
languages in the app like:
- javascript
- nim
- kotlin
- scala
- haskell
- ocaml
- python

Once youve entered these things the program can start asking comparisons
like this:

javascript or nim?

haskell or python?

scala or kotlin?

nim or scala?

...

After answering a whole bunch of these questions youll end up with an
ordering based on how youve ranked the items in comparison to the others,
E.g.,

1. haskell
2. scala
3. ocaml
4. nim
5. python
6. javascript
7. kotlin
...

In looking at this maybe I can draw some conclusions about myself or just
grab haskell and get coding. *shrug*

The application essentially functions as a user-guided sort using a very
basic comparison algorithm. Basically we are using the user to drive a
kind of selection sort or bubble sort.

Question: I wonder if different sorting algorithms would produce different
results? Ie, would using a quicksort approach result in somehow
influencing the user differently than a selection sort?

## Other ideas

- perhaps have pros/cons for each item
- challenge me with individual pros/cons instead of the actual item
- generally have some kind of descriptive attribute of each item and
compare the attributes instead of the items directly in order to get
an ordering thereby avoiding confronting me directly with the tough
questions?
- a slick interface
- collaborative! Let a group of people compare things for various reasons
and then combine the comparisons for a group rating
- initial ratings
- allow limiting to a certain number of questions, say I only want to
answer 5 questions to get a rating
- ratings over time so I can see how my preferences have change
- mobile app
- apply to other use cases
	- selecting jobs based on task or work context comparisons
	- ranking a todo list
	- selecting a restaraunt
- time each question so the user can determine later which questions were the
  hardest and which were the easiest?
	
