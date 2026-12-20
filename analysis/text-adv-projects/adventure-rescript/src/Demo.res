type screen
type widget
type timer
type date

type border = {@as("type") kind: string}
type screenOptions = {smartCSR: bool, title: string, ignoreLocked: array<string>}
type logOptions = {
  top: int,
  left: int,
  width: string,
  bottom: int,
  tags: bool,
  scrollable: bool,
  alwaysScroll: bool,
  border: border,
}
type inputOptions = {
  bottom: int,
  left: int,
  width: string,
  height: int,
  inputOnFocus: bool,
  label: string,
  keys: bool,
  border: border,
}

@module("blessed") @scope("default")
external makeScreen: screenOptions => screen = "screen"
@module("blessed") @scope("default")
external makeLog: logOptions => widget = "box"
@module("blessed") @scope("default")
external makeInput: inputOptions => widget = "textbox"
@send external append: (screen, widget) => unit = "append"
@send external render: screen => unit = "render"
@send external destroy: screen => unit = "destroy"
@send external key: (screen, array<string>, unit => unit) => unit = "key"
@send external pushLine: (widget, string) => unit = "pushLine"
@send external getLines: widget => array<string> = "getLines"
@send external scrollTo: (widget, int) => unit = "scrollTo"
@send external on: (widget, string, string => unit) => unit = "on"
@send external focus: widget => unit = "focus"
@send external setValue: (widget, string) => unit = "setValue"
@send external readInput: widget => unit = "readInput"
@new external now: unit => date = "Date"
@send external timeString: date => string = "toLocaleTimeString"
@val external setInterval: (unit => unit, int) => timer = "setInterval"
@val external setTimeout: (unit => unit, int) => timer = "setTimeout"
@val @scope("process") external exit: int => unit = "exit"

let main = () => {
  let screen = makeScreen({
    smartCSR: true, title: "ReScript Adventure", ignoreLocked: ["escape", "C-c"],
  })
  let logBox = makeLog({
    top: 0, left: 0, width: "100%", bottom: 3, tags: true,
    scrollable: true, alwaysScroll: true, border: {kind: "line"},
  })
  let input = makeInput({
    bottom: 0, left: 0, width: "100%", height: 3, inputOnFocus: true,
    label: " Enter Command ", keys: true, border: {kind: "line"},
  })
  screen->append(logBox)
  screen->append(input)

  let log = text => {
    logBox->pushLine(text)
    logBox->scrollTo(logBox->getLines->Array.length)
    screen->render
  }
  let quitting = ref(false)
  let quit = () =>
    if !quitting.contents {
      quitting := true
      log("\nThanks for playing!")
      let _ = setTimeout(() => {
        screen->destroy
        exit(0)
      }, 500)
    }
  let state = ref(Game.initialState)
  screen->key(["escape", "C-c"], quit)
  input->on("submit", text => {
    let text = text->String.trim
    if text != "" {
      log("\n> " ++ text)
      let (next, message, done_) = Game.handle(state.contents, text)
      state := next
      log(message)
      if done_ {quit()}
    }
    if !quitting.contents {
      input->setValue("")
      input->readInput
      screen->render
    }
  })
  input->focus
  log("--- THE RUSTY KEY ADVENTURE ---")
  log("Find the rusty key and enter the vault. Type 'help' for commands.")
  log(Game.describe(state.contents))
  input->readInput
  screen->render
  let _ = setInterval(() => log("[HEARTBEAT] Current Time: " ++ now()->timeString), 1000)
}

main()
