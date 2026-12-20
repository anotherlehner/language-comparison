Directory clone setPath(".") items foreach(item,
    kind := if(item type == "Directory", "[dir] ", "[file]")
    (kind .. " " .. item name) println
)
