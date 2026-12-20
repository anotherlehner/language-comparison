import * as fs from 'fs';
import * as process from 'process';

try {
  const currentDir = process.cwd();
  const files = fs.readdirSync(currentDir);

  console.log(`--- Contents of Current Directory (${currentDir}): ---`);
  files.forEach((file) => console.log(file));
  console.log("------------------------------------");
} catch (error) {
  const message = error instanceof Error ? error.message : String(error);
  console.error(`Error reading directory: ${message}`);
  process.exit(1);
}