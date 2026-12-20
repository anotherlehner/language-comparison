const fs = require('fs');

function parseLine(line) {
  if (line.length < 2) 
    throw new Error(`Input line too short: ${line}`);
  const num = parseInt(line.slice(1)), charCode = line[0];
  if (charCode !== 'L' && charCode !== 'R') 
    throw new Error(`Invalid direction code '${charCode}'. Expected 'L' or 'R' in line: ${line}`);
  return [charCode, num];
}

function loadFile(filePath) {
  try {
    return fs.readFileSync(filePath, 'utf8')
      .split('\n').map(l => l.trim()).filter(l => l).map(parseLine);
  } catch (error) {
    console.error(`An unexpected error occurred: ${error.message}`);
    return [];
  }
}

function enterCombination(turns) {
  const finalState = turns.reduce((state, [dir, num]) => {
    let newScale = dir === 'L' ? state.scale - num : state.scale + num;
    const isZero = newScale % 100 === 0;
    newScale = (newScale % 100 + 100) % 100;
    const newPassedZero = newScale === 0 && isZero ? state.passedZero + 1 : state.passedZero;
    return { scale: newScale, passedZero: newPassedZero };
  }, { scale: 50, passedZero: 0 });
  console.log(` Scale: ${finalState.scale}, passed zero: ${finalState.passedZero} times.`);
}

function main() {
  const resultList = loadFile("input.txt");
  resultList.length === 0 ? console.log("The resulting list is empty.") : enterCombination(resultList);
}

main();