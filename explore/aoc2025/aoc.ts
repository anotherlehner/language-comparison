import * as fs from 'fs';

type Direction = 'L' | 'R';
type Turn = [Direction, number];
interface State { scale: number; passedZero: number }

const parseLine = (line: string): Turn => {
  if (line.length < 2) throw new Error(`Input line too short: ${line}`);
  const [charCode, ...rest] = line;
  const num = parseInt(rest.join(''), 10);
  if (isNaN(num)) throw new Error(`Could not parse number from line: ${line}`);
  switch (charCode) {
    case 'L':
    case 'R':
      return [charCode, num] as Turn;
    default:
      throw new Error(`Invalid direction code '${charCode}'. Expected 'L' or 'R' in line: ${line}`);
  }
};

const loadFile = (filePath: string): Turn[] => {
  try {
    const lines = fs.readFileSync(filePath, 'utf8').split('\n').filter(l => l.trim() !== '');
    return lines.map(parseLine);
  } catch (error: any) {
    console.error(`An unexpected error occurred: ${error.message}`);
    return [];
  }
};

const enterCombination = (turns: Turn[]): void => {
  const finalState = turns.reduce((state: State, [dir, num]: Turn): State => {
    console.log(`  Direction: ${dir === 'L' ? 'Left' : 'Right'}, Value: ${num}`);
    let newScale = dir === 'L' ? state.scale - num : state.scale + num;
    newScale = dir === 'L' ? (newScale % 100 + 100) % 100 : newScale % 100;
    const newPassedZero = (newScale === 0) ? state.passedZero + 1 : state.passedZero;
    return { scale: newScale, passedZero: newPassedZero };
  }, { scale: 50, passedZero: 0 });
  console.log(` Scale: ${finalState.scale}, passed zero: ${finalState.passedZero} times.`);
};

const main = (): void => {
  const resultList = loadFile("input.txt");
  if (resultList.length === 0)
    console.log("The resulting list is empty.");
  else
    enterCombination(resultList);
};

main();