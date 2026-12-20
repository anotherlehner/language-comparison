import std/os
import raylib

const
  ScreenWidth: int32 = 800
  ScreenHeight: int32 = 450
  WindowTitle = "naylib Hello World"

proc main() =
  initWindow(ScreenWidth, ScreenHeight, WindowTitle)
  defer: closeWindow()

  setTargetFPS(60)

  while not windowShouldClose():
    beginDrawing()
    defer: endDrawing()

    clearBackground(RayWhite)
    drawText("Hello, World from Nim + naylib!", 190, 200, 20, LightGray)

when isMainModule:
  main()

