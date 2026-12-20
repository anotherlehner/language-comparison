local fs = require("luarocks.fs")

local function list_directory_contents()
    local count = 0
    for file in fs.dir(".") do
        print(file)
        count = count + 1
    end
    if count == 0 then
        print("(Directory is empty or command produced no output.)")
    end
end

list_directory_contents()