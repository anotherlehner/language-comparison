import fs from "node:fs";

const SIGNS = { L: -1, R: 1 };

function parseLine(raw) {
  const line = raw.trim();
  if (line.length < 2) throw new Error(`Input line too short: ${line}`);

  const code = line[0];
  const rawNum = line.slice(1).trim();
  const num = Number(rawNum);
  if (rawNum === "" || !Number.isInteger(num)) throw new Error(`Could not parse number from line: ${line}`);

  const sign = SIGNS[code];
  if (!sign) throw new Error(`Invalid direction code '${code}'. Expected 'L' or 'R'.`);

  return [sign, num];
}

function enterCombination(turns) {
  function stepDial(currentScale, sign, num) {
    const rawScale = currentScale + sign * num;
    return ((rawScale % 100) + 100) % 100;
  }

  let scale = 50;
  let zeros = 0;

  for (const [sign, num] of turns) {
    scale = stepDial(scale, sign, num);
    if (scale === 0) zeros += 1;
  }

  console.log(`Scale: ${scale}, passed zero: ${zeros} times.`);
}

function loadTurns(filePath) {
  const content = fs.readFileSync(filePath, "utf8");
  return content
    .split(/\r?\n/)
    .map((line) => line.trim())
    .filter((line) => line.length > 0)
    .map(parseLine);
}

try {
  const turns = loadTurns("input2.txt");

  if (turns.length === 0) console.log("The resulting list is empty.");
  else {
    console.log("Starting combination entry...");
    enterCombination(turns);
  }
} catch (err) {
  console.error(err.message);
}