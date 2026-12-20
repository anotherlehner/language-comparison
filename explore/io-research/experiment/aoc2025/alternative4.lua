local S = { L = -1, R = 1 }

local function parse_line(raw)
  local line = raw:match("^%s*(.-)%s*$")
  if #line < 2 then error("Input line too short: " .. line) end
  local code, num = line:sub(1, 1), tonumber(line:sub(2))
  if not num or num % 1 ~= 0 then error("Could not parse number from line: " .. line) end
  if not S[code] then error("Invalid direction code '" .. code .. "'. Expected 'L' or 'R'.") end
  return { S[code], num }
end

local function enter_combination(turns)
  local scale, zeros = 50, 0
  for _, t in ipairs(turns) do
    scale = (((scale + t[1] * t[2]) % 100) + 100) % 100
    if scale == 0 then zeros = zeros + 1 end
  end
  print(string.format("Scale: %d, passed zero: %d times.", scale, zeros))
end

local ok, res = pcall(function()
  local f, turns = assert(io.open("input2.txt", "r")), {}
  for l in f:lines() do if l:match("%S") then turns[#turns + 1] = parse_line(l) end end
  f:close(); return turns
end)
if not ok then io.stderr:write(tostring(res) .. "\n")
elseif #res == 0 then print("The resulting list is empty.")
else print("Starting combination entry..."); enter_combination(res) end