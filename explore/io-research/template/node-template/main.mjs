import { readFile } from 'node:fs/promises';
import { Io } from '@iolanguage/io';

const source = await readFile(new URL('./main.io', import.meta.url), 'utf8');
const io = await Io.load();

try {
  const { status } = await io.eval(source, {
    onOutput: (text) => process.stdout.write(text),
  });
  if (status !== 0) throw new Error(`Io program failed with status ${status}`);
} finally {
  io.dispose();
}
