local counts = {}

for id in io.read("*a"):gmatch("%S+") do
  id = tonumber(id)
  counts[id] = (counts[id] or 0) + 1
end

local ranked = {}
for id, count in pairs(counts) do
  ranked[#ranked + 1] = { id, count }
end

table.sort(ranked, function(a, b) return a[2] > b[2] end)
print(ranked[1][1] * ranked[2][1] * ranked[3][1])
