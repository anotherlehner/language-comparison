const fs = require('fs');

try {
  const dir = process.cwd();
  console.log(`--- Contents of Current Directory (${dir}): ---`);
  
  fs.readdirSync(dir).forEach(file => console.log(file));
  
  console.log('------------------------------------');
} catch (error) {
  console.error(`Error reading directory: ${error.message}`);
  process.exit(1);
}