// io-info
// Display information about the IO environment and configuration

args := System args

if(args isNil or(args size < 3)) then(
  writeln("Usage: io-info <mode> <argument>")
  return // returns from the whole program, not just the if-statement
) else(
  writeln("IO arguments: ", args)
)

if(args at(1) == "slots") then(
  writeln("IO slots information for '", args at(2), "':")
  obj := Lobby getSlot(args at(2)) 
  if(obj isNil) then(
    writeln("Slot not found")
    return
  ) else (
    obj slotNames sort foreach (println)
  )
)