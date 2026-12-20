Don't use a `body` tag in the view function structure because for some reason
in the elm reactor it produces an error if combined with updating and printing
a value. Not sure if this is an error on my part yet or a bug in the rector. The
same behavior doesn't occur outside the reactor in the generated js. Error is
something about cannot read property replaceData for update.

---

[Using the keyboard](http://www.elm-tutorial.org/en/03-subs-cmds/01-subs.html)

---

Radio tags are blank on the first display but when the ui is changed to display
the next set of radio buttons one of them is already checked! For some reason,
dynamically displaying a new radio button each time the old one is clicked
causes a new button to be rendered already selected even though the radio button
input is marked selected False by default.
