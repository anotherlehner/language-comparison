import fs from "node:fs";

const SIGNS = { L: -1, R: 1 };

function parseLine(raw) {
  const line = raw.trim();
  if (line.length < 2) throw new Error(`Input line too short: ${line}`);
  const num = Number(line.slice(1));
  if (!Number.isInteger(num) || line.slice(1).trim() === "")
    throw new Error(`Could not parse number from line: ${line}`);
  const sign = SIGNS[line[0]];
  if (!sign) throw new Error(`Invalid direction code '${line[0]}'. Expected 'L' or 'R'.`);
  return [sign, num];
}

function enterCombination(turns) {
  const [scale, zeros] = turns.reduce(([s, z], [sign, num]) => {
    const next = (((s + sign * num) % 100) + 100) % 100;
    return [next, z + (next === 0 ? 1 : 0)];
  }, [50, 0]);
  console.log(`Scale: ${scale}, passed zero: ${zeros} times.`);
}

try {
  const lines = fs.readFileSync("input2.txt", "utf8").split(/\r?\n/).filter((l) => l.trim() !== "");
  const turns = lines.map(parseLine);
  if (turns.length === 0) console.log("The resulting list is empty.");
  else { console.log("Starting combination entry..."); enterCombination(turns); }
} catch (err) {
  console.error(err.message);
}