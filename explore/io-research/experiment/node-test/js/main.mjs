// Node host for the Io guessing game. The JS-enabled Io VM calls back into
// this process for terminal input; Io calls Math.random through the JS bridge.
import { readFile } from 'node:fs/promises';
import { createInterface } from 'node:readline';
import { Io } from '@iolanguage/io';

const gameSource = await readFile(new URL('../io/game.io', import.meta.url), 'utf8');
const io = await Io.load();
const input = createInterface({ input: process.stdin, output: process.stdout });
const lines = input[Symbol.asyncIterator]();

globalThis.ioReadGuess = async () => {
  const next = await lines.next();
  return next.done ? null : next.value;
};

try {
  const { status } = await io.eval(gameSource, {
    onOutput: (text) => process.stdout.write(text),
  });
  if (status !== 0) throw new Error(`Io game failed with status ${status}`);
} finally {
  delete globalThis.ioReadGuess;
  input.close();
  io.dispose();
}
