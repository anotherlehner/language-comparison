const fs = require("node:fs");

const counts = new Map();
for (const line of fs.readFileSync(0, "utf8").trim().split(/\s+/)) {
  if (!line) continue;
  const id = Number(line);
  counts.set(id, (counts.get(id) ?? 0) + 1);
}

const product = [...counts]
  .sort((a, b) => b[1] - a[1])
  .slice(0, 3)
  .reduce((total, [id]) => total * id, 1);

console.log(product);
