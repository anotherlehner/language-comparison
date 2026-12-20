const fs = require('node:fs');
const process = require('node:process');

function listFiles() {
    const currentDir = process.cwd();
    
    fs.readdir(currentDir, (error, contents) => {
        if (error) {
            console.error(`Error reading directory: ${error.message}`);
            process.exit(1);
            return;
        }

        console.log(`--- Contents of Current Directory (${currentDir}): ---`);

        contents.forEach((filename) => {
            console.log(filename);
        });

        console.log("------------------------------------");
    });
}

listFiles();